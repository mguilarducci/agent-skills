# agent-skills

Tools for launching and supervising coding agents from inside Herdr.

## Contributing

Dev tools (bats, shellcheck, shfmt) are pinned in `mise.toml`:

```sh
mise trust && mise install
```

## herdr-subagent

Starts a Herdr subagent from an `hc` template, in a new worktree on a new
branch (`start`), and cleans it up once its work is merged (`close`).
`herdr-subagent --help` is the full reference, with tips for the parent agent.

### Install

```sh
ln -s "$PWD/scripts/herdr-subagent/herdr-subagent.sh" ~/.local/bin/herdr-subagent
```

### Usage

Run it from a Herdr terminal, inside a git repo:

```sh
herdr-subagent start --branch feat/login <<'EOF'
Add OAuth login. Push the branch and open a PR against main.
EOF
hc wait --children any        # returns on the next report, block or exit
herdr-subagent close feat/login   # once the PR is merged
```

### start

- `--branch <name>` (required): the new branch. The worktree goes to
  `<main-checkout-root>/.worktrees/<slug(branch)>`.
- `--base <branch>`: the Base branch, a branch on `origin` to start from
  (default `main`). `start` fetches it and creates the new branch from
  `origin/<base>`; no local branch is ever written. No `origin`, a failed
  fetch, or a base missing on `origin` exits 3 and creates nothing.
- `--template <name>`: the hc template to launch from (default
  `implementer-claude`). Templates are named `<role>-<harness>` and hold only
  frontmatter: the Harness, model, effort and permissions. The role's fixed
  rules live in `scripts/herdr-subagent/rules/<role>.md` (the role is the
  template name up to its last `-`), and `start` sends them ahead of your
  task, after a blank line and a `Task:` heading; a role with no rules file
  gets the task alone. hc adds the report-back target. The template must be
  listed by `hc templates`, which means a file at
  `~/.config/herdr-core/templates/<name>.md`. Copy or link the shipped ones
  (only `templates/`; `rules/` stays next to the script):

  ```sh
  mkdir -p ~/.config/herdr-core/templates
  ln -s "$PWD"/scripts/herdr-subagent/templates/*.md ~/.config/herdr-core/templates/
  ```

  `implementer-claude` runs Claude Code with `hc send` and `hc label` pre-allowed.
  `implementer-codex` runs Codex in its workspace-write sandbox with network
  access on: from inside that sandbox `hc` can't reach its core otherwise,
  and the child needs both `hc send` and `hc label`. A narrower alternative,
  untested: keep network access off and add a Codex rule of your own that
  allows just the `hc send` and `hc label` prefixes.
  `implementation-orchestrator-claude` starts an implementation orchestrator:
  it runs `herdr-implement-spec` for the spec issue the task names, dispatches
  its own Herdr subagents and reports the PR to its parent. It pre-allows
  `git`, `gh`, `hc`, `herdr-subagent`, `pr-watch` and the Skill, Agent, Read, Edit and
  Write tools, and adds `..` (the other worktrees under `.worktrees/`) as a
  working directory, so it can `cd` into its Herdr subagents' worktrees. Add
  your repo's test command to your copy, or it blocks on that prompt:

  ```sh
  herdr-subagent start --template implementation-orchestrator-claude \
    --branch orchestrate/84 --issue 84 <<<"Spec issue #84"
  ```

  A missing template exits 4 and creates nothing.
- `--parent <t>`: the live hc terminal that gets the reports (default
  `$HC_TERMINAL_ID`). Run it from an hc terminal, under `hc run --bg`, or pass
  `--parent`; without a live parent, `start` exits 4 and creates nothing.
- Labels: every Herdr subagent gets `subagent.repo` (the main checkout root),
  `subagent.branch` and `subagent.base`. `--issue <n>` (digits only) adds
  `subagent.issue`, and repeatable `--label k=v` adds your own. Keys under
  `subagent.`, `herdr.` or `where.`, and `where` itself, are reserved (exit 2). Find them with
  `hc ls --label subagent.repo=<root>`.
- The task is read only from stdin, byte-for-byte, trailing newlines
  included. Use a quoted heredoc so quotes, `$` and backticks survive:

  ```sh
  herdr-subagent start --branch fix/docs <<'EOF'
  Fix the "quoted" $HOME and `backtick` bits in the docs.
  EOF
  ```

  An empty or whitespace-only task, or stdin attached to a terminal, exits 2.
- On success (exit 0), and for exit 6, stdout is one JSON line; on other
  failures stdout is empty and stderr explains. The line is
  `{"terminal","name","branch","base","worktree","template","issue","labels","task_sent","reason"}`,
  where `issue` is a number or `null`, `labels` holds every label applied,
  and `reason` is hc's reason when `task_sent` is false and `null`
  otherwise. stderr carries only
  progress, errors, leftovers after a failure and one final `started` line.
- An existing branch, worktree path or live hc name is never reused: `start`
  exits 5 before creating anything. Pick another name and retry.

### close

`herdr-subagent close <branch>` takes no flags. It finds the terminal by its
`subagent.repo` and `subagent.branch` labels (a finished one too), kills it,
and removes the worktree. A worktree with uncommitted or untracked changes
exits 3 and touches nothing. It then fetches the base (the terminal's
`subagent.base` label, else `main`) and deletes the local branch only when its
tip is an ancestor of `origin/<base>`, as a merge commit leaves it. Otherwise
the branch is kept and the reason reported; a failed fetch keeps it too. The
terminal's hc record is removed last, so a rerun still knows the base. There
is no `--force`, and rerunning `close` after a partial failure finishes the
cleanup, even when only the local branch is left. `close` only removes the
worktree `start` creates, `<main-checkout-root>/.worktrees/<slug(branch)>`: a
branch checked out in the main checkout or in any other worktree is refused
(exit 2).

On exit 0 (the branch may be kept), stdout is one JSON line; on other
failures it is empty and stderr explains. The line is
`{"branch","worktree","terminal_removed","worktree_removed","branch_deleted","branch_kept_reason"}`.
`worktree` is `null` when none was found, `terminal_removed` is true once the
terminal's hc record is removed (a live one is killed first), and
`branch_kept_reason` is `null` once the branch is deleted.

### Exit codes

| code | `start` | `close` |
|---|---|---|
| 0 | started, task sent | closed (the branch may be kept; see the JSON) |
| 1 | git or hc failed after work started; leftovers are printed with the commands to remove them | git or hc failed midway; close again to finish |
| 2 | usage error, including a bad label or a TTY or empty stdin | usage error, including a branch checked out outside its `.worktrees/<slug>` |
| 3 | no `origin`, a failed fetch, or the base missing on `origin` | dirty worktree; nothing touched |
| 4 | missing git repo, `hc` (or a failing `hc ls` or `hc templates`), the template, or a live parent | missing git repo or `hc` |
| 5 | the branch, worktree path or live hc name already exists; pick another branch | no worktree, no labelled terminal and no local branch |
| 6 | started, but hc didn't deliver the task (`task_sent: false`, for example a trust dialog); the terminal and worktree are kept: read its screen, then send the task yourself | - |
| 130 | interrupted | interrupted |

After `start` exits 2 to 5, nothing was created.

See `herdr-subagent --help` for every flag and the tips for agents.

## pr-watcher

A skill for following a ready PR until it merges or closes. The agent that
needs to follow it (the implementation orchestrator, say) watches it itself:
it runs the change detector in the background and the harness wakes it when
the detector exits. No Herdr subagent watches on its behalf; see
`docs/adr/0004-the-coordinator-watches-its-own-prs.md`. It only detects and
reports.

Its change detector, `skills/pr-watcher/scripts/pr-watch` (Python 3.9+, the
standard library and `gh`), polls GitHub without spending tokens and prints
one `PR_WATCH_WAKE` line per change worth a wake. `pr-watch --help` is the
full reference. Each poll (every 120 s by default) costs one GraphQL query and
one REST call, about 30 of each per watched PR per hour, against the account's
separate GraphQL and REST limits (5,000 an hour each). A call refused for the
rate limit makes the detector wait for the reset instead of failing. The
`implementation-orchestrator-claude` Template allows it by name, so link it onto
`PATH`:

```sh
ln -s "$PWD/skills/pr-watcher/scripts/pr-watch" ~/.local/bin/pr-watch
```

State lives in `~/.local/agent-skills/pr-watcher/<host>-<owner>-<repo>-<n>/`
(`--state-root` or `$PR_WATCHER_STATE_ROOT` moves it). The detector is copied
from `pr-snapshot` in the `ce-babysit-pr` skill of
[EveryInc/compound-engineering-plugin](https://github.com/EveryInc/compound-engineering-plugin),
MIT licensed, Copyright (c) 2025 Every, trimmed of everything that acts on
the PR; its license is kept in `skills/pr-watcher/LICENSE`.

Tests: `bats skills/pr-watcher/scripts/test`.

## herdr-implement-spec

A skill that implements a spec and its tickets, launching each implementer as a
Herdr subagent. It is adapted from the `implement-spec` skill in
[mattpocock/skills](https://github.com/mattpocock/skills), MIT licensed,
Copyright (c) 2026 Matt Pocock; its license is kept in
`skills/herdr-implement-spec/LICENSE`.
