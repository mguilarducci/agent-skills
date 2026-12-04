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

**Watch**:
One background run of the change detector (`pr-watch watch <URL>`) that the agent following a ready PR starts itself, and re-arms after each wake until a final one. One per PR. It only detects; the agent logs what it saw.
_Avoid_: Watcher (the retired Herdr subagent that watched on its parent's behalf), babysitter, PR monitor

**Wake**:
One exit of the change detector (`pr-watch watch`), printed as a `PR_WATCH_WAKE` line with its reason. The agent that armed the watch turns each wake into one log line.
_Avoid_: Tick, event (an event is one change listed in a report)

**Direction**:
The level of the root map, based on the Linear Method: the set of initiatives a loose product idea is charted toward. It is not a document.
_Avoid_: Vision doc, strategy doc

**Map**:
A wayfinder map: one issue labelled `wayfinder:map`, whose child issues are its decision tickets.
_Avoid_: Roadmap, plan

**Chart**:
To draw a map for the first time: name its Destination, sketch the fog, create the first tickets. The other wayfinder mode is working the map, one ticket per session.
_Avoid_: Plan, map out

**Initiative**:
A planning level below the direction, based on the Linear Method: one bet with a measurable outcome. On GitHub, an issue labelled `level:initiative`, with no parent.
_Avoid_: Epic, theme

**Project**:
A planning level below the initiative, based on the Linear Method: one concrete feature with an outcome and a definition of done, sized for 1–3 people in 1–3 weeks. On GitHub, an issue labelled `level:project`, a native sub-issue of its initiative.
_Avoid_: Epic, milestone

**Issue (level)**:
A planning level below the project: one slice of the project that goes through one grilling session and one spec, like Linear's parent issue. On GitHub, an issue labelled `level:issue`, a native sub-issue of its project; its tickets come from `/to-tickets`. Not every GitHub issue is one: briefs, maps and tickets are GitHub issues too.
_Avoid_: Task, ticket, issue (alone, when the level is meant)

**Brief**:
The body of an initiative, project or issue (level): Why, What, Boundaries, in about 200 words. It says what and why, never how.
_Avoid_: Spec, PRD
