#!/usr/bin/env bats
# The first watch on a PR sends a baseline of its current state.

load test_helper

setup() {
	setup_stub
}

@test "the first watch prints one baseline wake line and exits 0" {
	watch_pr
	[ "$status" -eq 0 ]
	[ "$(printf '%s\n' "$output" | wc -l | tr -d ' ')" -eq 1 ]
	[[ "$output" == "PR_WATCH_WAKE reason=baseline url=$URL state=OPEN "* ]] || false
	[ "$(cat "$FX/polls")" -eq 1 ]
}

@test "the baseline lists feedback and failures that existed before the watch" {
	fx view 1 '.statusCheckRollup = [{"__typename":"CheckRun","name":"test","workflowName":"CI","status":"COMPLETED","conclusion":"FAILURE","detailsUrl":"https://ci/1"}]
		| .comments = [{"id":"IC_1","author":{"login":"alice"},"body":"please rename","url":"https://github.com/acme/widgets/pull/7#issuecomment-1"}]'
	fx merge 1 '.data.repository.pullRequest.mergeStateStatus = "UNSTABLE"'
	fx view 1 '.mergeStateStatus = "UNSTABLE" | .statusCheckRollup = [{"__typename":"CheckRun","name":"test","workflowName":"CI","status":"COMPLETED","conclusion":"FAILURE","detailsUrl":"https://ci/1"}]
		| .comments = [{"id":"IC_1","author":{"login":"alice"},"body":"please rename","url":"https://github.com/acme/widgets/pull/7#issuecomment-1"}]'
	threads_json 1 "[$(thread T1 C1 2026-01-01T00:00:00Z bob)]" >"$FX/threads.json"
	watch_pr
	[ "$status" -eq 0 ]
	[[ "$output" == *"reason=baseline"* ]] || false
	run --separate-stderr "$PRW" snapshot "$URL"
	[ "$status" -eq 0 ]
	line1="$(printf '%s\n' "$output" | head -n 1)"
	[ "$line1" = "[pr-watcher] baseline $URL | head 1111111 | checks 0 passed, 1 failed, 0 pending | 1 open threads | mergeability UNSTABLE" ]
	[[ "$output" == *"- check: CI/test finished FAILURE https://ci/1"* ]] || false
	[[ "$output" == *"- comment: new comment by alice https://github.com/acme/widgets/pull/7#issuecomment-1"* ]] || false
	[[ "$output" == *"- thread: new review thread on src/a.py:3 by bob https://github.com/acme/widgets/pull/7#discussion_C1"* ]] || false
}

@test "the state lives in one directory per PR under the state root" {
	watch_pr
	[ "$status" -eq 0 ]
	[ -f "$STATE_DIR/state.json" ]
	[ "$(state_json | jq -r .last_wake.reason)" = "baseline" ]
	[ ! -e "$STATE_DIR/watch.pid" ]
}

@test "--state-root overrides PR_WATCHER_STATE_ROOT" {
	watch_pr --state-root "$SANDBOX/other"
	[ "$status" -eq 0 ]
	[ -f "$SANDBOX/other/github.com-acme-widgets-7/state.json" ]
	[ ! -e "$STATE_DIR" ]
}

@test "the default state root is ~/.local/agent-skills/pr-watcher" {
	unset PR_WATCHER_STATE_ROOT
	HOME="$SANDBOX/home" watch_pr
	[ "$status" -eq 0 ]
	[ -f "$SANDBOX/home/.local/agent-skills/pr-watcher/github.com-acme-widgets-7/state.json" ]
}

@test "gh always runs with NO_COLOR set" {
	# shellcheck disable=SC2016 # the line is for the stub, expanded there
	sed -i.bak '2i\
printf "%s\\n" "${NO_COLOR-unset}" >>"$FX/no_color"
' "$STUBS/gh"
	CLICOLOR_FORCE=1 GH_FORCE_TTY=1 watch_pr
	[ "$status" -eq 0 ]
	[ "$(sort -u "$FX/no_color")" = "1" ]
}

@test "a second watch after the baseline sends no new baseline" {
	watch_pr
	[[ "$output" == *"reason=baseline"* ]] || false
	watch_pr --max-runtime 0.3
	[ "$status" -eq 0 ]
	[[ "$output" == *"reason=max-runtime"* ]] || false
}

@test "a PR that is not a GitHub pull request URL exits 2" {
	for bad in 7 acme/widgets#7 https://github.com/acme/widgets/issues/7 ''; do
		run --separate-stderr "$PRW" watch "$bad"
		[ "$status" -eq 2 ]
		[ -z "$output" ]
	done
}
