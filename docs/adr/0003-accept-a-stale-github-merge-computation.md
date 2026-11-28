# pr-watch accepts a stale GitHub merge computation, with a disclosure

`pr-watch` trusts GitHub's mergeability only when the REST base tip, the GraphQL base and the test merge (`potentialMergeCommit`) agree, so a stale verdict is never reported as fact. One case is accepted anyway: the head and both base reads agree, and only the test merge's base parent lags behind the base tip. GitHub can keep that old test merge for 20 minutes or more, sometimes indefinitely, after the base moves, and polling does not refresh it. Rejecting it would leave a PR that is fine to merge without a `merge-ready` report, and nobody would be told. The report shows `mergeability CLEAN (stale GitHub merge computation)` so the reader knows. GitHub recomputes at merge time.

This follows the source detector (`pr-snapshot` in ce-babysit-pr, `BASE_REF_STALE_COMPUTATION`), and departs from the wording of issue #75 ("mergeability reported only when it is proven against the current base").

## Considered options

- Strict proof only: no false readiness, but a missed `merge-ready` with no signal at all.
- Accept the stale computation silently: hides the lag from the reader.

## Consequences

- A `conflict` or `behind` change can also be reported from a stale computation of the current head, with the same disclosure in the status line.
- A test merge of an older head is still never trusted.
