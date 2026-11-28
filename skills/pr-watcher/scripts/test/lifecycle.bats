#!/usr/bin/env bats
# Refusals, ownership, runtime limit, errors and resuming a watch.

load test_helper

setup() {
	setup_stub
}

elapsed() {
	python3 -c 'import sys,time; print(time.time() - float(sys.argv[1]))' "$1"
}

@test "a draft PR is refused with a draft wake, and a later watch sends the baseline" {
	fx view 1 '.isDraft = true'
	watch_pr
	[ "$status" -eq 0 ]
	[[ "$output" == "PR_WATCH_WAKE reason=draft "* ]] || false
	run --separate-stderr "$PRW" snapshot "$URL"
	[[ "$output" == *"- draft: the PR is a draft; not watching it"* ]] || false
	fx view 2 '.isDraft = false'
	watch_pr
	[[ "$output" == *"reason=baseline"* ]] || false
}

@test "max-runtime stops the watch after its wall-clock limit" {
	start="$(python3 -c 'import time; print(time.time())')"
	watch_pr --max-runtime 0.5
	[[ "$output" == *"reason=baseline"* ]] || false
	watch_pr --max-runtime 0.5
	[ "$status" -eq 0 ]
	[[ "$output" == "PR_WATCH_WAKE reason=max-runtime url=$URL state=OPEN events=0 "* ]] || false
	python3 -c 'import sys; sys.exit(0 if float(sys.argv[1]) >= 0.5 else 1)' "$(elapsed "$start")"
	run --separate-stderr "$PRW" snapshot "$URL"
	[[ "$output" == *"Stopped after"* ]] || false
}

@test "the runtime clock carries over re-arms and restarts after a final wake" {
	set_comments 2 '[{"id":"IC_2","author":{"login":"a"},"body":"one","url":"u2"}]'
	watch_pr --max-runtime 1
	[[ "$output" == *"reason=baseline"* ]] || false
	sleep 0.6
	# A re-arm shares the run's clock: about 0.4 s are left.
	watch_pr --max-runtime 1
	[[ "$output" == *"reason=comment"* ]] || false
	sleep 0.6
	watch_pr --max-runtime 1
	[[ "$output" == *"reason=max-runtime"* ]] || false
	# After max-runtime, a new watcher gets a fresh clock.
	start="$(python3 -c 'import time; print(time.time())')"
	watch_pr --max-runtime 0.5
	[[ "$output" == *"reason=max-runtime"* ]] || false
	python3 -c 'import sys; sys.exit(0 if float(sys.argv[1]) >= 0.5 else 1)' "$(elapsed "$start")"
}

@test "a watch restarted after max-runtime resumes without repeating events or a baseline" {
	set_comments 1 '[{"id":"IC_1","author":{"login":"a"},"body":"one","url":"u1"}]'
	watch_pr
	[[ "$output" == *"reason=baseline"* ]] || false
	watch_pr --max-runtime 0.2
	[[ "$output" == *"reason=max-runtime"* ]] || false
	set_comments 3 '[{"id":"IC_1","author":{"login":"a"},"body":"one","url":"u1"},{"id":"IC_2","author":{"login":"b"},"body":"two","url":"u2"}]'
	watch_pr
	[[ "$output" == *"reason=comment"* ]] || false
	[[ "$output" == *"events=1"* ]] || false
	run --separate-stderr "$PRW" snapshot "$URL"
	[[ "$output" == *"by b u2"* ]] || false
	[[ "$output" != *"by a u1"* ]] || false
}

@test "five failing gh calls in a row back off, then wake with error and keep the state" {
	watch_pr
	printf '1' >"$FX/view.2.exit"
	printf 'HTTP 502: Bad Gateway' >"$FX/view.2.err"
	start="$(python3 -c 'import time; print(time.time())')"
	watch_pr --interval 0.1 --backoff-cap 0.15
	[ "$status" -eq 0 ]
	[[ "$output" == "PR_WATCH_WAKE reason=error url=$URL state=OPEN "* ]] || false
	[ "$(cat "$FX/polls")" -eq 6 ]
	# Waits of 0.1, 0.15, 0.15 and 0.15 s: doubling, capped.
	python3 -c 'import sys; sys.exit(0 if 0.5 <= float(sys.argv[1]) < 2 else 1)' "$(elapsed "$start")"
	run --separate-stderr "$PRW" snapshot "$URL"
	[[ "$output" == *"Error: PR query failed: HTTP 502: Bad Gateway"* ]] || false
	[ -f "$STATE_DIR/state.json" ]
}

@test "a failure followed by a success resets the count" {
	watch_pr
	for n in 2 3 4 5; do printf '1' >"$FX/view.$n.exit"; done
	printf '0' >"$FX/view.6.exit"
	for n in 7 8 9 10; do printf '1' >"$FX/view.$n.exit"; done
	printf '0' >"$FX/view.11.exit"
	set_head 11 "$H2"
	watch_pr --interval 0.01
	[[ "$output" == *"reason=head"* ]] || false
}

@test "a failing review-thread read counts as a gh failure" {
	watch_pr
	printf '1' >"$FX/threads.exit"
	watch_pr --interval 0.01
	[[ "$output" == *"reason=error"* ]] || false
}

@test "a second watch is refused while the first is alive" {
	watch_pr
	"$PRW" watch "$URL" --interval 5 --settle 1000 >"$SANDBOX/first.out" 2>&1 &
	first=$!
	for _ in $(seq 50); do
		[ -f "$STATE_DIR/watch.pid" ] && break
		sleep 0.05
	done
	[ "$(cat "$STATE_DIR/watch.pid")" = "$first" ]
	watch_pr
	kill "$first"
	wait "$first" || true
	[ "$status" -eq 4 ]
	[ -z "$output" ]
	[[ "$stderr" == *"another watch (pid $first) owns $URL"* ]] || false
	[ ! -e "$STATE_DIR/watch.pid" ]
}

@test "a watch whose owner died is taken over" {
	watch_pr
	sh -c 'exit 0' &
	dead=$!
	wait "$dead"
	printf '%s\n' "$dead" >"$STATE_DIR/watch.pid"
	set_head 2 "$H2"
	watch_pr
	[ "$status" -eq 0 ]
	[[ "$output" == *"reason=head"* ]] || false
	[ ! -e "$STATE_DIR/watch.pid" ]
}

@test "snapshot without a watch exits 5" {
	run --separate-stderr "$PRW" snapshot "$URL"
	[ "$status" -eq 5 ]
	[[ "$stderr" == *"no watch state"* ]] || false
}

@test "snapshot --json carries the wake and the status line" {
	watch_pr
	run --separate-stderr "$PRW" snapshot "$URL" --json
	[ "$status" -eq 0 ]
	[ "$(printf '%s' "$output" | jq -r .reason)" = "baseline" ]
	[[ "$(printf '%s' "$output" | jq -r .status)" == "[pr-watcher] baseline $URL | head 1111111"* ]] || false
}

@test "the report names the stack" {
	fx view 1 '.baseRefName = "feat-base" | .headRefName = "feat"'
	fx merge 1 '.data.repository.pullRequest.baseRefName = "feat-base"'
	printf '%s' '[{"number":6,"url":"https://github.com/acme/widgets/pull/6","state":"OPEN","baseRefName":"main","headRefName":"feat-base","isCrossRepository":false}]' >"$FX/parents.json"
	printf '%s' '[{"number":8,"url":"https://github.com/acme/widgets/pull/8","state":"OPEN","baseRefName":"feat","headRefName":"feat-2","isCrossRepository":false}]' >"$FX/dependents.json"
	watch_pr
	run --separate-stderr "$PRW" snapshot "$URL"
	[[ "$output" == *"Stack: parent #6 (OPEN) https://github.com/acme/widgets/pull/6; dependents #8 (OPEN) https://github.com/acme/widgets/pull/8"* ]] || false
}

@test "help and usage errors" {
	run --separate-stderr "$PRW" --help
	[ "$status" -eq 0 ]
	[[ "$output" == *"PR_WATCH_WAKE reason=<r>"* ]] || false
	run --separate-stderr "$PRW"
	[ "$status" -eq 2 ]
	run --separate-stderr "$PRW" watch "$URL" --interval -1
	[ "$status" -eq 2 ]
	run --separate-stderr "$PRW" frobnicate "$URL"
	[ "$status" -eq 2 ]
}

@test "the license notice of the copied detector ships with the skill" {
	grep -q "Copyright (c) 2025 Every" "$BATS_TEST_DIRNAME/../../LICENSE"
	grep -q "MIT" "$BATS_TEST_DIRNAME/../../LICENSE"
	grep -q "EveryInc/compound-engineering-plugin" "$PRW"
}

@test "a watch that takes over from a dead owner starts a fresh runtime clock" {
	watch_pr
	sleep 0.7
	sh -c 'exit 0' &
	dead=$!
	wait "$dead"
	printf '%s\n' "$dead" >"$STATE_DIR/watch.pid"
	start="$(python3 -c 'import time; print(time.time())')"
	watch_pr --max-runtime 0.6
	[[ "$output" == *"reason=max-runtime"* ]] || false
	python3 -c 'import sys; sys.exit(0 if float(sys.argv[1]) >= 0.6 else 1)' "$(elapsed "$start")"
}

@test "a rate-limited gh call waits for the reset instead of counting as a failure" {
	watch_pr
	for n in 2 3 4 5 6 7; do printf '1' >"$FX/view.$n.exit"; done
	printf 'gh: API rate limit exceeded for user ID 1. (HTTP 403)' >"$FX/view.2.err"
	printf '0' >"$FX/view.8.exit"
	set_head 8 "$H2"
	watch_pr --interval 0.01
	[[ "$output" == *"reason=head"* ]] || false
	grep -q '^api rate_limit' "$FX/calls"
}

@test "the wait for a rate-limit reset lasts until the reset" {
	watch_pr
	printf '1' >"$FX/view.2.exit"
	printf 'API rate limit exceeded (HTTP 429)' >"$FX/view.2.err"
	printf '0' >"$FX/view.3.exit"
	set_head 3 "$H2"
	reset="$(python3 -c 'import time; print(int(time.time()) + 2)')"
	printf '{"resources":{"core":{"remaining":4000,"reset":1},"graphql":{"remaining":0,"reset":%s}}}' "$reset" >"$FX/ratelimit.json"
	watch_pr --interval 0.01
	[[ "$output" == *"reason=head"* ]] || false
	python3 -c 'import sys,time; sys.exit(0 if time.time() >= float(sys.argv[1]) else 1)' "$reset"
}
