#!/usr/bin/env bats
# After the baseline, each change on the PR wakes the watch with its reason.
# Poll 1 is the baseline; fixtures for poll 2 on are what the next watch sees.

load test_helper

setup() {
	setup_stub
	watch_pr
	[[ "$output" == *"reason=baseline"* ]] || false
}

# The report of the last wake.
report() {
	run --separate-stderr "$PRW" snapshot "$URL"
	[ "$status" -eq 0 ]
}

check_run() {
	printf '{"__typename":"CheckRun","name":"%s","workflowName":"CI","status":"%s","conclusion":%s,"detailsUrl":"https://ci/%s"}' \
		"$1" "$2" "$3" "$1"
}

@test "a new head wakes with head, its author and a link to the commit" {
	set_head 2 "$H2"
	watch_pr
	[ "$status" -eq 0 ]
	[[ "$output" == "PR_WATCH_WAKE reason=head url=$URL state=OPEN events=1 "* ]] || false
	report
	[[ "$output" == *"- head: head 1111111 -> 2222222 by dev $URL/commits/$H2"* ]] || false
	[[ "$output" != *"force-push"* ]] || false
}

@test "a force-push is called out on the head change" {
	set_head 2 "$H2"
	printf '%s' '{"status":"diverged"}' >"$FX/compare.json"
	watch_pr
	[[ "$output" == *"reason=head"* ]] || false
	report
	[[ "$output" == *"head 1111111 -> 2222222 (force-push)"* ]] || false
}

@test "a new head that merges the base into the branch is reported as an unrequested base merge" {
	set_head 2 "$H2"
	fx merge 2 ".data.repository.pullRequest.headRef.target.parents.nodes = [{\"oid\":\"$H1\"},{\"oid\":\"$B1\"}]
		| .data.repository.pullRequest.headRefOid = \"$H2\"
		| .data.repository.pullRequest.potentialMergeCommit.parents.nodes[1].oid = \"$H2\""
	watch_pr
	[[ "$output" == *"reason=head"* ]] || false
	report
	[[ "$output" == *"- unrequested-base-merge: head 2222222 merges base main (bbbbbbb) into the branch by dev"* ]] || false
}

@test "a retargeted base wakes with base" {
	fx view 2 '.baseRefName = "develop"'
	watch_pr
	[[ "$output" == *"reason=base"* ]] || false
	report
	[[ "$output" == *"- base: base main -> develop"* ]] || false
}

@test "becoming and then no longer CONFLICTING each wake with conflict" {
	set_merge 2 CONFLICTING DIRTY
	watch_pr
	[[ "$output" == *"reason=conflict"* ]] || false
	report
	[[ "$output" == *"mergeability CONFLICTING"* ]] || false
	[[ "$output" == *"- conflict: became CONFLICTING"* ]] || false
	set_merge 3 MERGEABLE CLEAN
	watch_pr
	[[ "$output" == *"reason=conflict"* ]] || false
	report
	[[ "$output" == *"- conflict: no longer CONFLICTING"* ]] || false
}

@test "becoming BEHIND wakes with behind" {
	set_merge 2 MERGEABLE BEHIND
	watch_pr
	[[ "$output" == *"reason=behind"* ]] || false
	report
	[[ "$output" == *"- behind: became BEHIND"* ]] || false
}

@test "mergeability not proven against the current base is never reported" {
	set_merge 2 CONFLICTING DIRTY
	jq -nc --arg b "$B2" '{object: {sha: $b}}' >"$FX/baseref.2.json"
	watch_pr --max-runtime 0.3
	[[ "$output" == *"reason=max-runtime"* ]] || false
	report
	[[ "$output" == *"mergeability unproven"* ]] || false
}

@test "a test merge of an older head is not proof" {
	set_merge 2 MERGEABLE BEHIND
	fx merge 2 ".data.repository.pullRequest.mergeStateStatus = \"BEHIND\"
		| .data.repository.pullRequest.potentialMergeCommit.parents.nodes[1].oid = \"$H2\""
	watch_pr --max-runtime 0.3
	[[ "$output" == *"reason=max-runtime"* ]] || false
}

@test "CI waiting on maintainer approval of a fork PR wakes with approval-gate" {
	fx view 2 '.isCrossRepository = true'
	printf '%s' '{"workflow_runs":[{"status":"action_required","conclusion":null}]}' >"$FX/runs.2.json"
	watch_pr
	[[ "$output" == *"reason=approval-gate"* ]] || false
	report
	[[ "$output" == *"- approval-gate: 1 workflow run(s) waiting for maintainer approval $URL/checks"* ]] || false
}

@test "a finished check wakes with check, and the last one with checks-done" {
	fx view 2 ".statusCheckRollup = [$(check_run lint COMPLETED '"SUCCESS"'), $(check_run test IN_PROGRESS null)]"
	watch_pr
	[[ "$output" == *"reason=check "* ]] || false
	[[ "$output" == *"checks=1/0/1"* ]] || false
	report
	[[ "$output" == *"- check: CI/lint finished SUCCESS https://ci/lint"* ]] || false
	fx view 3 ".statusCheckRollup = [$(check_run lint COMPLETED '"SUCCESS"'), $(check_run test COMPLETED '"FAILURE"')]"
	fx merge 3 '.data.repository.pullRequest.mergeStateStatus = "UNSTABLE"'
	watch_pr
	[[ "$output" == *"reason=checks-done"* ]] || false
	report
	[[ "$output" == *"checks 1 passed, 1 failed, 0 pending"* ]] || false
	[[ "$output" == *"- check: CI/test finished FAILURE"* ]] || false
	[[ "$output" == *"- checks-done: all 2 checks finished: 1 passed, 1 failed"* ]] || false
	[[ "$output" != *"CI/lint"* ]] || false
}

@test "checks from an older head are ignored" {
	fx view 2 ".statusCheckRollup = [$(check_run test COMPLETED '"FAILURE"')]"
	fx merge 2 '.data.repository.pullRequest.mergeStateStatus = "UNSTABLE"'
	watch_pr
	[[ "$output" == *"reason=checks-done"* ]] || false
	set_head 3 "$H2"
	fx view 3 ".headRefOid = \"$H2\" | .statusCheckRollup = [$(check_run test IN_PROGRESS null)]"
	watch_pr
	[[ "$output" == *"reason=head"* ]] || false
	[[ "$output" == *"checks=0/0/1"* ]] || false
	report
	[[ "$output" != *"FAILURE"* ]] || false
}

@test "a submitted review wakes with review, its verdict, author and link" {
	reviews_json '[{"id":"PRR_1","url":"https://github.com/acme/widgets/pull/7#pullrequestreview-1","state":"CHANGES_REQUESTED","author":{"login":"carol"}}]' >"$FX/reviews.2.json"
	watch_pr
	[[ "$output" == *"reason=review"* ]] || false
	report
	[[ "$output" == *"- review: review CHANGES_REQUESTED by carol https://github.com/acme/widgets/pull/7#pullrequestreview-1"* ]] || false
}

@test "a new thread on a later page of review threads wakes with thread" {
	threads_json c2 "[$(thread T1 C1 2026-01-01T00:00:00Z bob)]" >"$FX/threads.2.json"
	threads_json 1 "[$(thread T2 C2 2026-01-02T00:00:00Z dana)]" >"$FX/threads-c2.json"
	watch_pr
	[[ "$output" == *"reason=thread"* ]] || false
	[[ "$output" == *"threads=2"* ]] || false
	report
	[[ "$output" == *"new review thread on src/a.py:3 by dana"* ]] || false
	[[ "$output" == *"new review thread on src/a.py:3 by bob"* ]] || false
}

@test "an edited comment in a known thread wakes with thread" {
	threads_json 1 "[$(thread T1 C1 2026-01-01T00:00:00Z bob)]" >"$FX/threads.2.json"
	watch_pr
	[[ "$output" == *"reason=thread"* ]] || false
	threads_json 1 "[$(thread T1 C1 2026-01-01T00:00:00Z bob | jq -c '.comments.nodes[0].lastEditedAt = "2026-01-03T00:00:00Z"')]" >"$FX/threads.3.json"
	watch_pr
	[[ "$output" == *"reason=thread"* ]] || false
	report
	[[ "$output" == *"- thread: new or edited comment in the thread on src/a.py:3 by bob"* ]] || false
}

@test "a conversation comment wakes with comment, its author and link" {
	set_comments 2 '[{"id":"IC_2","author":{"login":"cursor[bot]"},"body":"LGTM","url":"https://github.com/acme/widgets/pull/7#issuecomment-2"}]'
	watch_pr
	[[ "$output" == *"reason=comment"* ]] || false
	report
	[[ "$output" == *"- comment: new comment by cursor https://github.com/acme/widgets/pull/7#issuecomment-2"* ]] || false
}

@test "comments arriving in a burst are coalesced into one wake" {
	set_comments 2 '[{"id":"IC_2","author":{"login":"a"},"body":"one","url":"u2"}]'
	set_comments 4 '[{"id":"IC_2","author":{"login":"a"},"body":"one","url":"u2"},{"id":"IC_3","author":{"login":"b"},"body":"two","url":"u3"}]'
	watch_pr --coalesce 0.4
	[[ "$output" == *"reason=comment"* ]] || false
	[[ "$output" == *"events=2"* ]] || false
	[ "$(cat "$FX/polls")" -gt 5 ]
}

@test "a merged PR wakes with terminal, which wins over other changes" {
	set_head 2 "$H2"
	fx view 2 ".state = \"MERGED\" | .headRefOid = \"$H2\""
	watch_pr
	[[ "$output" == *"reason=terminal url=$URL state=MERGED"* ]] || false
	report
	[[ "$output" == *"- terminal: PR MERGED"* ]] || false
	[[ "$output" == *"- head: head 1111111 -> 2222222"* ]] || false
}

@test "the state directory is removed once the terminal report is read" {
	fx view 2 '.state = "CLOSED"'
	watch_pr
	[[ "$output" == *"reason=terminal"* ]] || false
	[ -d "$STATE_DIR" ]
	report
	[ ! -e "$STATE_DIR" ]
}

@test "a ready PR going back to draft wakes with draft and keeps the state" {
	fx view 2 '.isDraft = true'
	watch_pr
	[[ "$output" == *"reason=draft"* ]] || false
	report
	[[ "$output" == *"- draft: the PR went back to draft"* ]] || false
	[ -f "$STATE_DIR/state.json" ]
}

@test "a quiet, CLEAN PR with finished checks wakes once with merge-ready" {
	fx view 2 ".statusCheckRollup = [$(check_run test COMPLETED '"SUCCESS"')]"
	watch_pr
	[[ "$output" == *"reason=checks-done"* ]] || false
	watch_pr --settle 0.3
	[[ "$output" == *"reason=merge-ready"* ]] || false
	report
	[[ "$output" == *"[pr-watcher] merge-ready $URL | head 1111111 | checks 1 passed, 0 failed, 0 pending | 0 open threads | mergeability CLEAN"* ]] || false
	watch_pr --settle 0.3 --max-runtime 0.6
	[[ "$output" == *"reason=max-runtime"* ]] || false
}

@test "a re-arm with a longer settle window can wake merge-ready again" {
	watch_pr --settle 0.1
	[[ "$output" == *"reason=merge-ready"* ]] || false
	watch_pr --settle 0.4
	[[ "$output" == *"reason=merge-ready"* ]] || false
}

@test "no merge-ready while a check is pending or mergeability is unproven" {
	fx view 2 ".statusCheckRollup = [$(check_run test IN_PROGRESS null)]"
	watch_pr --settle 0 --max-runtime 0.3
	[[ "$output" == *"reason=max-runtime"* ]] || false
	rm "$FX/view.2.json"
	jq -nc --arg b "$B2" '{object: {sha: $b}}' >"$FX/baseref.json"
	watch_pr --settle 0 --max-runtime 0.3
	[[ "$output" == *"reason=max-runtime"* ]] || false
}

@test "a test merge whose base parent lags counts, with a disclosure, so merge-ready still arrives" {
	fx merge 2 ".data.repository.pullRequest.potentialMergeCommit.parents.nodes[0].oid = \"$B2\""
	watch_pr --settle 0.1
	[[ "$output" == *"reason=merge-ready"* ]] || false
	report
	[[ "$output" == *"mergeability CLEAN (stale GitHub merge computation)"* ]] || false
}

# A check GitHub reports as IN_PROGRESS with a conclusion and a completion time.
stuck_check() {
	printf '{"__typename":"CheckRun","name":"test","workflowName":"CI","status":"IN_PROGRESS","conclusion":"SUCCESS","completedAt":"2026-01-01T00:00:00Z","databaseId":9,"detailsUrl":"https://github.com/acme/widgets/actions/runs/5/job/9"}'
}

@test "a check stuck IN_PROGRESS with a conclusion is finished once its run, job, suite and workflow agree" {
	fx view 2 ".statusCheckRollup = [$(stuck_check)]"
	printf '{"head_sha":"%s","conclusion":"success","completed_at":"x","check_suite":{"id":4}}' "$H1" >"$FX/checkrun.json"
	printf '{"id":9,"head_sha":"%s","conclusion":"success","completed_at":"x"}' "$H1" >"$FX/job.json"
	printf '{"head_sha":"%s","status":"completed","conclusion":"success"}' "$H1" >"$FX/suite.json"
	printf '{"head_sha":"%s","status":"completed","conclusion":"success"}' "$H1" >"$FX/workflow.json"
	watch_pr
	[[ "$output" == *"reason=checks-done"* ]] || false
	[[ "$output" == *"checks=1/0/0"* ]] || false
}

@test "a stuck check stays pending without that agreement" {
	fx view 2 ".statusCheckRollup = [$(stuck_check)]"
	printf '{"head_sha":"%s","conclusion":"success","completed_at":"x","check_suite":{"id":4}}' "$H1" >"$FX/checkrun.json"
	printf '{"id":9,"head_sha":"%s","conclusion":"success","completed_at":"x"}' "$H1" >"$FX/job.json"
	printf '{"head_sha":"%s","status":"in_progress","conclusion":null}' "$H1" >"$FX/suite.json"
	printf '{"head_sha":"%s","status":"completed","conclusion":"success"}' "$H1" >"$FX/workflow.json"
	watch_pr --max-runtime 0.3
	[[ "$output" == *"reason=max-runtime"* ]] || false
	[[ "$output" == *"checks=0/0/1"* ]] || false
}

@test "a conversation comment on a later page wakes with comment" {
	comments_json c2 '[{"id":"IC_1","author":{"login":"a"},"body":"one","url":"u1"}]' >"$FX/comments.2.json"
	comments_json 1 '[{"id":"IC_2","author":{"login":"b"},"body":"two","url":"u2"}]' >"$FX/comments-c2.json"
	watch_pr
	[[ "$output" == *"reason=comment"* ]] || false
	[[ "$output" == *"events=2"* ]] || false
}

@test "a base merge whose parents could not be read is reported once they can be" {
	set_head 2 "$H2"
	jq -c '.data.repository.pullRequest.headRef = null' "$FX/merge.2.json" >"$FX/m" && mv "$FX/m" "$FX/merge.2.json"
	watch_pr
	[[ "$output" == *"reason=head"* ]] || false
	fx merge 3 ".data.repository.pullRequest.headRef.target.parents.nodes = [{\"oid\":\"$H1\"},{\"oid\":\"$B1\"}]
		| .data.repository.pullRequest.headRefOid = \"$H2\"
		| .data.repository.pullRequest.potentialMergeCommit.parents.nodes[1].oid = \"$H2\""
	watch_pr
	[[ "$output" == *"reason=unrequested-base-merge"* ]] || false
	report
	[[ "$output" == *"- unrequested-base-merge: head 2222222 merges base main (bbbbbbb) into the branch"* ]] || false
}

@test "a poll of a same-repo PR costs one GraphQL query and one REST call" {
	before="$(cat "$FX/polls")"
	rm "$FX/calls"
	watch_pr --max-runtime 0.4
	[[ "$output" == *"reason=max-runtime"* ]] || false
	polls=$(($(cat "$FX/polls") - before))
	[ "$polls" -gt 2 ]
	[ "$(grep -c '^api graphql' "$FX/calls")" -eq "$polls" ]
	[ "$(grep -c 'git/ref/heads/main' "$FX/calls")" -eq "$polls" ]
	# Nothing else: every call is logged with its argv, so count call lines.
	[ "$(grep -cE '^(api|pr) ' "$FX/calls")" -eq $((2 * polls)) ]
}

@test "checks past the first page of the rollup are read too" {
	fx view 2 ".statusCheckRollup = [$(check_run lint COMPLETED '"SUCCESS"')]"
	jq -nc '{data: {repository: {object: {statusCheckRollup: {contexts: {
		nodes: [{"__typename":"CheckRun","name":"test","status":"COMPLETED","conclusion":"FAILURE","detailsUrl":"https://ci/test"}],
		pageInfo: {hasNextPage: false, endCursor: null}}}}}}}' >"$FX/contexts-k2.json"
	fx merge 2 '.data.repository.pullRequest.mergeStateStatus = "UNSTABLE"'
	watch_pr
	[[ "$output" == *"reason=checks-done"* ]] || false
	[[ "$output" == *"checks=1/1/0"* ]] || false
}
