# Agent skills

Tools for launching and supervising coding agents from inside Herdr.

## Language

**Herdr subagent**:
A coding agent launched through `hc` as a child of the current terminal, working in its own worktree.
_Avoid_: Sub, hc subagent, worker

**Native subagent**:
A subagent the harness runs in its own process (for example Claude Code's Agent tool), with no `hc` terminal of its own.
_Avoid_: Normal subagent, built-in subagent

**Harness**:
The agent program a Herdr subagent runs, such as Claude Code or Codex.
_Avoid_: Agent type, CLI, model

**Cross-harness**:
A Herdr subagent whose harness differs from the parent's harness. It is always launched through `hc`.

**Implementation orchestrator**:
A Herdr subagent started from an `implementation-orchestrator-<harness>` Template that runs `herdr-implement-spec` for one spec issue, dispatching its own Herdr subagents, and reports the PR to its parent.
_Avoid_: Coordinator, orchestrator subagent

**Base branch**:
The branch on `origin` a Herdr subagent's worktree is created from; `main` unless another is given. `start` fetches it and branches from `origin/<base>`; local branches are never written.
_Avoid_: Source branch, parent branch, Base update (the v1 step that rewrote the local base branch; retired)

**Template**:
An `hc` template a Herdr subagent is started from: a frontmatter-only Markdown file named `<role>-<harness>`, whose `command` sets the Harness, model, effort and permissions. The role's fixed rules are not in it: they live in `scripts/herdr-subagent/rules/<role>.md` and are sent with the task. A different setup is a different Template.
_Avoid_: Preset, profile, harness config

**Close**:
Cleaning up a Herdr subagent: kill and remove its terminal, remove its worktree when it is clean, and delete its branch only once merged into `origin/<base>`. Unmerged work is always kept.
_Avoid_: Cleanup, teardown, kill (that ends only the terminal's program)

**Watcher**:
A Herdr subagent on Haiku, started from the `watcher-claude` Template on branch `watch/pr-<n>` and labelled `pr=<URL>`, that follows one ready PR and reports every change on it to its parent. One per PR. It only detects and reports.
_Avoid_: Babysitter, PR monitor

**Wake**:
One exit of the change detector (`pr-watch watch`), printed as a `PR_WATCH_WAKE` line with its reason. The watcher turns each wake into one report.
_Avoid_: Tick, event (an event is one change listed in a report)
