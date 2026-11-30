---
name: herdr-implement-spec
description: "Implement the result of /to-spec and /to-tickets in code, with Herdr subagents."
license: MIT (derived from mattpocock/skills implement-spec; see LICENSE)
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

The goal is the entire spec implemented on a single **integration branch**, `merge-branch/<name>`: each ticket lands there through its own **ticket PR**, and one **integration PR** from `merge-branch/<name>` to the default branch closes the spec and every ticket.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed.

Start every subagent with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** are **Herdr subagents**: call the Skill tool with `dispatching-herdr-subagents` before launching any. They run in the background, so launch as many as the **frontier** allows for maximum concurrency.

## The PRs and the issues

**Ticket PRs.** One per ticket, opened by its implementer as a draft, into the ticket's **PR base** (see **The frontier and stacking**):

- **Title:** one Conventional Commit for that ticket, `<type>(<scope>): <summary>`, in the style of the repo's `git log`.
- **Body:** the `pr` skill's template, with **Evidence** from the tests run on the ticket branch, ending with the line `Closes #<ticket>`. The PR for the final integration review's fixes (step 8) has no ticket: it ends with `Part of #<spec>` instead.

You merge ticket PRs, as step 6 says, with a merge commit, never squash. The user merges the integration PR; never merge it. A merge commit is why a PR stacked above a merged one only needs a retarget, never a rebase. A ticket is **landed** once its ticket PR is merged into `merge-branch/<name>`.

**The integration PR.** One, from `merge-branch/<name>` to the default branch, and only you open it:

- **Title:** one Conventional Commit for the whole spec, in the style of the repo's `git log`. It names what the spec delivers, never a single ticket.
- **Body:** the `pr` skill's template (call the Skill tool with `pr`), written for the whole diff `origin/<default-branch>...merge-branch/<name>`. Its **Evidence** is real output from running the tests on `merge-branch/<name>`, pasted from that run, never written from memory. The body ends with a last section:

  ```markdown
  ## Closes

  Closes #<spec>
  Closes #<ticket>
  ```

  with one `Closes #<n>` line for the spec and for each ticket.

Issues close only when the integration PR merges, through those lines: a ticket PR's `Closes #<ticket>` targets a non-default branch, so it only links the two. This overrides the issue tracker's **Close** convention: never run `gh issue close`, never post a closing comment, and never write `Fixes` or `Resolves`. Every subagent's task says: close no issue. A landed ticket stays open until the integration PR merges.

## The frontier and stacking

A blocker is **open** until its ticket PR is merged into `merge-branch/<name>` (`gh pr list --head <blocker branch> --state merged` lists it). This overrides the issue tracker's **Count open blockers** convention: issue state does not count, since issues close only with the integration PR.

For each ticket, count its open blockers:

| Open blockers | What you do | PR base |
|---|---|---|
| 0 | launch it | `merge-branch/<name>` |
| exactly 1, its implementer is running, and its branch is on origin (`git ls-remote --heads origin <branch>`) | launch it, **stacked** on the blocker | the blocker's branch |
| anything else: 2 or more, or 1 whose branch is not on origin yet or whose ticket went to the user | it waits | |

A stack is linear: a ticket stacks on one blocker at most. A blocker's branch reaches origin when its implementer opens its draft PR; leave pushing it to that implementer. Recount whenever an implementer reports, a ticket PR merges, or a ticket goes to the user.

## Steps

1. Read the spec and tickets to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. Ensure the exploration subagent can save files - it should save its markdown notes in a directory outside the repo, accessible by all future subagents. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch `merge-branch/<name>` from the default branch and push it. Open the integration PR as a draft once you merge the first ticket PR (a branch with no commits ahead of the default branch can't open one), as in **The PRs and the issues**.

4. Launch a fresh **implementer subagent** for each ticket the frontier allows, with its own ticket branch and `--base <PR base>`. Its task gives pointers to the ticket and the spec, and says:
   - its PR base; confirm the worktree is based on `origin/<PR base>`, and reset onto it if not;
   - call the Skill tool with `tdd` to build the ticket;
   - before every report, merge the tip of `origin/<PR base>` into its branch; never rebase;
   - open the ticket PR as a draft into the PR base, titled and written as in **The PRs and the issues**, ending with `Closes #<ticket>`;
   - close no issue.

   Only you link stacks, with the `gh stack` extension: when a stacked implementer reports its draft PR, link the two PRs, bottom to top: `gh stack link <blocker PR URL> <PR URL>`.

5. When an implementer reports its draft PR, review it, in at most 5 **rounds**. Keep the implementer open.
   - A round: from its worktree, so that `HEAD` is the ticket branch, call the Skill tool with `code-review`, with fixed point `origin/<PR base>` and the ticket and the spec as its spec.
   - The review **passes** when it reports no real issue on Standards or Spec. Optional and style suggestions don't hold it.
   - If it does not pass, write it to a file outside the repo and send its path to the same implementer with `hc send`: fix every issue, rerun the tests, merge the PR base tip in again, and report. Check its fixes in its worktree (`git log`, `git diff`), then run the next round.
   - When it passes, tell the implementer with `hc send` that the review passed. It runs `gh pr ready` and reports the PR URL again. Only on that second report, watch the PR yourself: call the Skill tool with `pr-watcher`, section **Watch a PR**. Never start a Herdr subagent to watch it.
   - If round 5 still does not pass, the ticket goes to the user:
     - close its implementer with `herdr-subagent close <ticket branch>` (an unmerged branch is kept);
     - if you watch its PR, stop that watch (pr-watcher, **Stop watching**);
     - leave its PR a draft;
     - label its issue `ready-for-human`;
     - report to the user (or to your parent, if you are a subagent) the PR link, the remaining issues and the path of the last findings file.

     Tickets blocked by it keep waiting; the rest of the frontier goes on.

6. Follow your implementers with `hc wait --children any` and your PRs' wakes as the pr-watcher skill says: log every wake, and re-arm or drop watches on final wakes. A ticket PR that wakes with `draft` is armed again on its implementer's next ready report. A ticket PR's `merge-ready` is the one wake where you don't do what that skill says: you don't tell the user it is ready for them to merge, you merge it yourself:
   - read its base with `gh pr view <PR URL> --json baseRefName`;
   - if the base is `merge-branch/<name>`, run `gh pr merge <PR URL> --merge`, with no other flag (no `--squash`, `--auto` or `--delete-branch`) and no `gh stack` command after it;
   - if the base is anything else (a stacked PR whose blocker has not merged yet), only log the wake and re-arm; the retarget wakes it, and you merge it on the `merge-ready` that follows;
   - if `gh pr merge` fails, report its error to the user (or to your parent, if you are a subagent) and re-arm the watch; don't retry and don't fix anything.

   After any of these, re-arm the watch. Close nothing right after a merge: the `terminal` wake that follows does the cleanup below.

   When a ticket PR wakes with `terminal` and the PR merged:
   - first, if a PR is stacked on it, retarget that PR to `merge-branch/<name>` with `gh pr edit <PR URL> --base merge-branch/<name>`, unless `gh pr view <PR URL> --json baseRefName` shows GitHub already did, and tell its implementer with `hc send` that its PR base is now `merge-branch/<name>`;
   - then close its implementer: `herdr-subagent close <ticket branch>`;
   - recount the frontier.

   If it wakes with `terminal` and the PR was closed unmerged, tell the user; the tickets it blocks keep waiting.

7. If this changes the **frontier** of available tickets, kick off more **implementer subagents** to work on the new tickets. This allows for maximum concurrency.

8. Once every ticket is landed, from a checkout at `origin/merge-branch/<name>`, call the Skill tool with `code-review`, with fixed point `origin/<default-branch>` and the spec as its spec, to review how the tickets fit together. If it raises issues, fix them all in a single fresh **implementer subagent**, through the same flow as a ticket: PR base `merge-branch/<name>`, steps 4 to 6, landed when you merge it in step 6.

9. Only once every ticket PR, including that fix, is merged: look for the integration PR with `gh pr list --head merge-branch/<name>`.
   - If there is one, rewrite its title and body against the final diff, as in **The PRs and the issues**, with `gh pr edit`, and mark it ready with `gh pr ready`.
   - If there is none, open it ready, with that title and body: `gh pr create --base <default-branch> --head merge-branch/<name>`, without `--draft`.

   Then, by who you are:
   - **A Herdr subagent** (your task came with an `hc from`): do not watch it; your parent does. Do step 10, then report to your parent the integration PR and the integration branch.
   - **Otherwise:** watch it as in step 5, and follow it until a final wake. On its `merge-ready`, tell the user it is ready to merge; never merge it. Then do step 10 and report the integration PR, the integration branch and that final wake.

   If a ticket went to the user, the run cannot finish: leave the integration PR a draft (or unopened, if no ticket PR merged), and report what is pending: each ticket that went to the user with its PR, and each ticket still waiting on it or stacked on it.

10. Stop every watch still running (pr-watcher, **Stop watching**). Clean up all **implementer subagent** terminals, worktrees and branches with `herdr-subagent close`. It keeps a stacked ticket's branch, since that branch never merges into its blocker's: once its PR is merged, delete it with `git branch -D <ticket branch>`.
