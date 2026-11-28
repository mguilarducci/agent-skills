# Is a review still coming?

Adapted from `references/settle.md` of ce-babysit-pr (EveryInc/compound-engineering-plugin, MIT).

A `merge-ready` wake means the PR has been quiet for the settle window (300 s by default), is `CLEAN` against the current base, and all its checks finished with none failed. Being quiet does not mean no review is coming: a reviewer can still be working, or not have started yet. Decide that before you report `merge-ready`.

## Look once, everywhere

Read the current head with `gh`:

```sh
gh pr view <URL> --json headRefOid,reviewRequests,latestReviews,reviews,comments,reactionGroups
gh pr checks <URL>
```

Look at every place where a review can announce itself: reactions on the PR body, conversation comments, the check runs on this head, and the reviews.

A place you could not read (a failed request, or results cut at a page limit) is not an empty place. Read it again. If you still cannot read it, treat it like a reviewer that announced itself and has nothing to show yet.

## A review is still coming when

- a check run that is a reviewer's review is still running;
- a reviewer announced itself (an 👀 reaction, a "reviewing…" comment) and has produced nothing for this head that accounts for that review;
- a reviewer reviewed an earlier head and not this one;
- a review is requested (`reviewRequests`) and that reviewer has not reviewed this head.

A standing 👀 is not proof that work goes on: reviewers do not remove it when they finish. Look for what that reviewer produced on this head. A review, a comment or a check run from that reviewer that reached a final state means it stopped. A timeout or a skip is not an approval.

An app reviewer has two logins: REST adds `[bot]` (`cursor[bot]`), GraphQL and `gh pr view` do not (`cursor`). Compare logins without the suffix.

A missing signal tells you nothing. Many reviewers announce nothing and just post, so never wait only because something is absent.

## What to do

- **No review coming:** report the wake.
- **A review coming:** re-arm with `pr-watch watch <URL> --settle 900` and send nothing. Another change wakes you sooner anyway.
- **Woken again by `merge-ready` with the same review still missing:** re-arm once more with `--settle 1800` only if that reviewer has taken that long before on this PR. Otherwise, or after 1800, report the wake and add one line saying which review you could not confirm.

Readiness is a report for the user to decide on, never an approval to merge.
