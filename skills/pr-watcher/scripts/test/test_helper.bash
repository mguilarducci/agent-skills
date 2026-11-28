# Shared setup for pr-watch bats tests.
# Tests drive pr-watch as a process: a stubbed `gh` on PATH replays canned
# responses, and the state lives in a throwaway directory. The real `gh` is
# never reachable.

bats_require_minimum_version 1.5.0

# shellcheck disable=SC2034 # used by the .bats files
{
	PRW="$BATS_TEST_DIRNAME/../pr-watch"
	URL="https://github.com/acme/widgets/pull/7"
	H1=1111111111111111111111111111111111111111
	H2=2222222222222222222222222222222222222222
	H3=3333333333333333333333333333333333333333
	B1=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
	B2=cccccccccccccccccccccccccccccccccccccccc
	P0=0000000000000000000000000000000000000000
	M1=eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee
}

# The gh stub. Every combined PR query (GraphQL with potentialMergeCommit)
# starts a new poll and bumps the counter in $FX/polls. Each call is
# classified into a kind (pr, threads, reviews, comments, baseref, runs,
# workflow, job, checkrun, suite, ratelimit, parents, dependents, compare)
# and answered from $FX/<kind>.<n>.json for the highest n <= the current
# poll, else $FX/<kind>.json. A matching .exit file sets the exit status
# (default 0) and a .err file the stderr. The combined PR query is built
# from the view, merge, threads, reviews and comments fixtures (their first
# pages), and fails with the first of their .exit/.err files that is set.
# Later pages are the kinds threads-<cursor>, comments-<cursor> and
# contexts-<cursor>; when $FX/contexts-k2.json exists, the checks have a
# second page with cursor k2. Every
# call is logged to $FX/calls.
setup_stub() {
	SANDBOX="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	STUBS="$SANDBOX/stubs"
	FX="$SANDBOX/fx"
	mkdir -p "$STUBS" "$FX"
	cat >"$STUBS/gh" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >>"$FX/calls"
kind=unknown
cursor_kind() {
	kind="$1"
	for a in "${@:2}"; do
		case "$a" in cursor=*) kind="$1-${a#cursor=}" ;; esac
	done
}
case "$1 $2" in
"pr list")
	case " $* " in *" --head "*) kind=parents ;; *) kind=dependents ;; esac
	;;
"api graphql")
	case "$*" in
	*potentialMergeCommit*)
		n=$(($(cat "$FX/polls" 2>/dev/null || echo 0) + 1))
		printf '%s\n' "$n" >"$FX/polls"
		kind=pr
		;;
	*statusCheckRollup*) cursor_kind contexts "$@" ;;
	*reviewThreads*) cursor_kind threads "$@" ;;
	*"reviews("*) cursor_kind reviews "$@" ;;
	*"comments("*) cursor_kind comments "$@" ;;
	esac
	;;
"api rate_limit") kind=ratelimit ;;
"api "*)
	case "$*" in
	*/git/ref/*) kind=baseref ;;
	*/actions/runs/[0-9]*) kind=workflow ;;
	*/actions/runs*) kind=runs ;;
	*/actions/jobs/*) kind=job ;;
	*/check-runs/*) kind=checkrun ;;
	*/check-suites/*) kind=suite ;;
	*/compare/*) kind=compare ;;
	esac
	;;
esac
poll=$(cat "$FX/polls" 2>/dev/null || echo 0)
# pick <kind> <ext>: the fixture file for this poll, if any.
pick() {
	local i=$poll
	while [ "$i" -ge 1 ]; do
		if [ -e "$FX/$1.$i.$2" ]; then
			printf '%s' "$FX/$1.$i.$2"
			return 0
		fi
		i=$((i - 1))
	done
	if [ -e "$FX/$1.$2" ]; then printf '%s' "$FX/$1.$2"; fi
}
if [ "$kind" = pr ]; then
	for k in view merge threads reviews comments; do
		f="$(pick "$k" exit)"
		if [ -n "$f" ] && [ "$(cat "$f")" != 0 ]; then
			e="$(pick "$k" err)"
			[ -z "$e" ] || cat "$e" >&2
			exit "$(cat "$f")"
		fi
	done
	jq -nc --slurpfile v "$(pick view json)" --slurpfile m "$(pick merge json)" \
		--slurpfile t "$(pick threads json)" --slurpfile r "$(pick reviews json)" \
		--slurpfile c "$(pick comments json)" --argjson more "$([ -e "$FX/contexts-k2.json" ] && echo true || echo false)" '
		($v[0]) as $view | ($m[0].data.repository) as $repo |
		{data: {repository: {defaultBranchRef: $repo.defaultBranchRef, pullRequest: (
			($view | del(.statusCheckRollup, .comments, .mergeable, .mergeStateStatus))
			+ ($repo.pullRequest | {mergeable, mergeStateStatus, baseRef, headRef, potentialMergeCommit})
			+ {commits: {nodes: [{commit: {oid: $view.headRefOid, statusCheckRollup: {contexts: {
				nodes: [($view.statusCheckRollup // [])[] | if .__typename == "CheckRun"
					then (. + {checkSuite: {workflowRun: (if .workflowName then {workflow: {name: .workflowName}} else null end)}}) | del(.workflowName)
					else . end],
				pageInfo: (if $more then {hasNextPage: true, endCursor: "k2"} else {hasNextPage: false, endCursor: null} end)}}}}]},
			reviewThreads: $t[0].data.repository.pullRequest.reviewThreads,
			reviews: $r[0].data.repository.pullRequest.reviews,
			comments: $c[0].data.repository.pullRequest.comments})}}}'
	exit 0
fi
f="$(pick "$kind" json)"
[ -z "$f" ] || cat "$f"
f="$(pick "$kind" err)"
[ -z "$f" ] || cat "$f" >&2
f="$(pick "$kind" exit)"
if [ -n "$f" ]; then exit "$(cat "$f")"; fi
exit 0
STUB
	chmod +x "$STUBS/gh"
	export FX
	export PATH="$STUBS:/usr/bin:/bin"
	export PR_WATCHER_STATE_ROOT="$SANDBOX/state"
	STATE_DIR="$PR_WATCHER_STATE_ROOT/github.com-acme-widgets-7"

	jq -nc --arg h "$H1" --arg url "$URL" '{
		state: "OPEN", isDraft: false, headRefOid: $h, baseRefName: "main",
		headRefName: "feat", isCrossRepository: false, url: $url, number: 7,
		mergeable: "MERGEABLE", mergeStateStatus: "CLEAN", reviewDecision: "",
		statusCheckRollup: []}' >"$FX/view.json"
	jq -nc --arg h "$H1" --arg b "$B1" --arg p "$P0" --arg m "$M1" '{data: {repository: {
		defaultBranchRef: {name: "main"},
		pullRequest: {
			mergeable: "MERGEABLE", mergeStateStatus: "CLEAN",
			headRefOid: $h, baseRefName: "main",
			baseRef: {target: {oid: $b}},
			headRef: {target: {author: {name: "Dev", user: {login: "dev"}},
				parents: {nodes: [{oid: $p}]}}},
			potentialMergeCommit: {oid: $m, parents: {nodes: [{oid: $b}, {oid: $h}]}}}}}}' >"$FX/merge.json"
	jq -nc --arg b "$B1" '{object: {sha: $b}}' >"$FX/baseref.json"
	threads_json 1 '[]' >"$FX/threads.json"
	reviews_json '[]' >"$FX/reviews.json"
	comments_json 1 '[]' >"$FX/comments.json"
	printf '%s' '{"workflow_runs":[]}' >"$FX/runs.json"
	printf '%s' '[]' >"$FX/parents.json"
	printf '%s' '[]' >"$FX/dependents.json"
	printf '%s' '{"status":"ahead"}' >"$FX/compare.json"
	printf '%s' '{"resources":{"core":{"remaining":5000,"reset":0},"graphql":{"remaining":5000,"reset":0}}}' >"$FX/ratelimit.json"
}

# A review-thread GraphQL page holding the threads in JSON array $2. $1 is
# "1" for the last page, or the cursor of the next page.
threads_json() {
	jq -nc --arg next "$1" --argjson nodes "$2" '{data: {repository: {pullRequest: {
		reviewThreads: {nodes: $nodes,
			pageInfo: {hasNextPage: ($next != "1"), endCursor: (if $next == "1" then null else $next end)}}}}}}'
}

# A reviews GraphQL page holding the reviews in JSON array $1.
reviews_json() {
	jq -nc --argjson nodes "$1" '{data: {repository: {pullRequest: {
		reviews: {nodes: $nodes, pageInfo: {hasNextPage: false, endCursor: null}}}}}}'
}

# A conversation-comments GraphQL page holding the comments in JSON array
# $2. $1 is "1" for the last page, or the cursor of the next page.
comments_json() {
	jq -nc --arg next "$1" --argjson nodes "$2" '{data: {repository: {pullRequest: {
		comments: {nodes: $nodes,
			pageInfo: {hasNextPage: ($next != "1"), endCursor: (if $next == "1" then null else $next end)}}}}}}'
}

# From poll $1 on, the conversation comments are the JSON array $2.
set_comments() {
	comments_json 1 "$2" >"$FX/comments.$1.json"
}

# One unresolved review thread: id $1, last comment id $2, its time $3 and
# author $4.
thread() {
	jq -nc --arg id "$1" --arg c "$2" --arg at "$3" --arg who "${4:-rev}" '{
		id: $id, isResolved: false, path: "src/a.py", line: 3,
		comments: {nodes: [{id: $c, url: ("https://github.com/acme/widgets/pull/7#discussion_" + $c),
			createdAt: $at, lastEditedAt: null, author: {login: $who}}]}}'
}

# Writes the fixture of kind $1 for poll $2 from the default one, edited by
# the jq filter $3.
fx() {
	jq -c "$3" "$FX/$1.json" >"$FX/$1.$2.json"
}

# From poll $1 on, the PR head is $2 (in the PR view and the merge identity).
set_head() {
	fx view "$1" ".headRefOid = \"$2\""
	fx merge "$1" ".data.repository.pullRequest.headRefOid = \"$2\"
		| .data.repository.pullRequest.potentialMergeCommit.parents.nodes[1].oid = \"$2\""
}

# From poll $1 on, mergeability is $2 / $3 (mergeable / mergeStateStatus).
set_merge() {
	fx view "$1" ".mergeable = \"$2\" | .mergeStateStatus = \"$3\""
	fx merge "$1" ".data.repository.pullRequest.mergeable = \"$2\"
		| .data.repository.pullRequest.mergeStateStatus = \"$3\""
}

# Runs one watch with short timings; extra flags in "$@" override them.
watch_pr() {
	run --separate-stderr "$PRW" watch "$URL" --interval 0.02 --settle 1000 \
		--coalesce 0 --max-runtime 20 "$@"
}

# The state file's JSON.
state_json() {
	cat "$STATE_DIR/state.json"
}
