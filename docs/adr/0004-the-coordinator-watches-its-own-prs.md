# The coordinator watches its own PRs

The agent that follows a ready PR (the implementation orchestrator, or whoever dispatched the implementer) runs `pr-watch watch <URL>` itself, in the background, and the harness wakes it when the detector exits. It no longer starts a **watcher**, a Herdr subagent on Haiku that ran the detector and relayed each wake with `hc send`.

The watcher put a message hop between the detector and the coordinator, and that hop failed silently. A watcher stopped, and its parent never heard: either the `hc send` was never sent, or it was lost. `hc wait --children any` kept returning nothing about it, and the coordinator waited forever on a PR nobody watched anymore. With the detector as the coordinator's own background task, its exit is tracked by the harness: there is no message to lose, and a crash is an exit like any other.

## Considered options

- Keep the watcher and make the parent check on it (`hc ls`, read its screen, time out): more supervision code for a role whose only job is to forward one line.
- Keep the watcher and have it report through files the parent reads: still a second agent, and the parent still has to notice it died.

## Consequences

- The coordinator needs a harness that runs a command in the background and wakes it on exit (Claude Code's Bash `run_in_background`). The `implementation-orchestrator-claude` Template pre-allows `pr-watch`.
- Wakes are handled on the coordinator's model, not on Haiku. `pr-watch watch` spends no tokens while it waits, so the cost is one turn per wake.
- A coordinator that is itself a Herdr subagent never ends its turn to wait for a wake: its parent's `hc wait --children any` takes a turn that ended for a report. It waits in `hc wait --children any` on its live children instead, and the wake reaches it between two calls. A ticket PR is only watched while its implementer is alive, so there is always a child to wait on. With no live children `hc wait` returns at once, so the integration PR, watched when every implementer is closed, is handed to the parent in the final report, and the parent watches it.
- The coordinator keeps its own list of the PRs it watches, and stops any still-running watch before it reports done.
- The `watcher-claude` Template and `rules/watcher.md` are removed. The detector's state in `~/.local/agent-skills/pr-watcher/` is unchanged, so a watch resumes where a watcher left off.
