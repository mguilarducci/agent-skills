---
name: herdr-implement-spec
description: "Implement the result of /to-spec and /to-tickets in code, with Herdr subagents."
disable-model-invocation: true
license: MIT (derived from mattpocock/skills implement-spec; see LICENSE)
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

The goal is the entire spec implemented on a single **integration branch**, `merge-branch/<name>`, and one PR from it to the default branch that closes the spec and every ticket.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed.

Start every subagent with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** are **Herdr subagents**: call the Skill tool with `dispatching-herdr-subagents` before launching any. They run in the background, so launch as many as the **frontier** allows for maximum concurrency.

## The PR and the issues

There is one PR, from `merge-branch/<name>` to the default branch, and only you open it. Every subagent's task says: open no PR and close no issue.

The PR is:

- **Title:** one Conventional Commit for the whole spec, `<type>(<scope>): <summary>`, in the style of the repo's `git log`. It names what the spec delivers, never a single ticket.
- **Body:** the `pr` skill's template (call the Skill tool with `pr`), written for the whole diff `origin/<default-branch>...merge-branch/<name>`. Its **Evidence** is real output from running the tests on `merge-branch/<name>`, pasted from that run, never written from memory. The body ends with a last section:

  ```markdown
  ## Closes

  Closes #<spec>
  Closes #<ticket>
  ```

  with one `Closes #<n>` line for the spec and for each ticket.

Issues close only when this PR merges, through those lines. This overrides the issue tracker's **Close** convention: never run `gh issue close`, never post a closing comment, and never write `Fixes` or `Resolves`. A merged ticket stays open until the PR merges.

## Steps

1. Read the spec and tickets to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. Ensure the exploration subagent can save files - it should save its markdown notes in a directory outside the repo, accessible by all future subagents. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch `merge-branch/<name>` from the default branch and push it. Implementers start from `origin/merge-branch/<name>`, so it is pushed again after every merge in step 6. After the first merge in step 6 (a branch with no commits ahead of the default branch can't open one), open the PR as a draft, as in **The PR and the issues**.

4. Launch a fresh **implementer subagent** for each ticket, with the integration branch as its base and its own ticket branch. Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - calls the Skill tool with `tdd` to build the ticket;
   - merges the integration branch tip into its own branch before reporting done.

5. Once an **implementer subagent** reports done, review its ticket before merging it. Keep the implementer open while the review runs: don't close it until step 6 merges its work.
   - From its worktree, so that `HEAD` is the ticket branch, call the Skill tool with `code-review`, with fixed point `origin/merge-branch/<name>` and the ticket and the spec as its spec.
   - If the review raises issues, write it to a file outside the repo and send its path to that same implementer with `hc send`. Tell it to fix every issue, rerun the tests, merge the integration branch tip into its branch again, and report done.
   - Check its fixes in its worktree (`git log`, `git diff`), then go to step 6.

6. Merge the reviewed work with a **merger subagent**: a Herdr subagent based on `merge-branch/<name>`, one at a time. It merges the ticket branch into its own branch, reruns the tests, and pushes with `git push origin HEAD:merge-branch/<name>`, a fast-forward. Then close both: `herdr-subagent close <merger-branch>` and `herdr-subagent close <ticket-branch>`.

7. If this changes the **frontier** of available tickets, kick off more **implementer subagents** to work on the new tickets. This allows for maximum concurrency.

8. Once all tickets are complete, from a checkout at `origin/merge-branch/<name>`, call the Skill tool with `code-review`, with fixed point `origin/<default-branch>` and the spec as its spec, to review how the tickets fit together. Fix all issues raised by the code review in a single fresh **implementer subagent**, and merge its work as in step 6.

9. Rewrite the PR's title and body against the final diff, as in **The PR and the issues**, with `gh pr edit`, and mark it ready with `gh pr ready`. Report the PR and the integration branch.

10. Clean up all **implementer subagent** terminals, worktrees and branches.
