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

# The gh stub. Every `gh pr view` starts a new poll and bumps the counter in
# $FX/polls. Each call is classified into a kind (view, merge, threads,
# reviews, comments, baseref, runs, workflow, job, checkrun, suite, parents,
# dependents, compare) and answered from
# $FX/<kind>.<n>.json for the highest n <= the current poll, else
# $FX/<kind>.json. A matching .exit file sets the exit status (default 0)
# and a .err file the stderr. A review-thread page after the first is the
# kind threads-<cursor>, and of conversation comments comments-<cursor>. Every call is logged to $FX/calls.
setup_stub() {
	SANDBOX="$(cd "$BATS_TEST_TMPDIR" && pwd -P)"
	STUBS="$SANDBOX/stubs"
	FX="$SANDBOX/fx"
	mkdir -p "$STUBS" "$FX"
	cat >"$STUBS/gh" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >>"$FX/calls"
kind=unknown
case "$1 $2" in
"pr view")
	n=$(($(cat "$FX/polls" 2>/dev/null || echo 0) + 1))
	printf '%s\n' "$n" >"$FX/polls"
	kind=view
	;;
"pr list")
	case " $* " in *" --head "*) kind=parents ;; *) kind=dependents ;; esac
	;;
"api graphql")
	case "$*" in
	*reviewThreads*)
		kind=threads
		for a in "$@"; do
			case "$a" in cursor=*) kind="threads-${a#cursor=}" ;; esac
		done
		;;
	*potentialMergeCommit*) kind=merge ;;
	*"reviews("*) kind=reviews ;;
	*"comments("*)
		kind=comments
		for a in "$@"; do
			case "$a" in cursor=*) kind="comments-${a#cursor=}" ;; esac
		done
		;;
	esac
	;;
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
pick() {
	local i=$poll
	while [ "$i" -ge 1 ]; do
		if [ -e "$FX/$kind.$i.$1" ]; then
			printf '%s' "$FX/$kind.$i.$1"
			return 0
		fi
		i=$((i - 1))
	done
	if [ -e "$FX/$kind.$1" ]; then printf '%s' "$FX/$kind.$1"; fi
}
f="$(pick json)"
[ -z "$f" ] || cat "$f"
f="$(pick err)"
[ -z "$f" ] || cat "$f" >&2
f="$(pick exit)"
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
		statusCheckRollup: [], comments: []}' >"$FX/view.json"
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
