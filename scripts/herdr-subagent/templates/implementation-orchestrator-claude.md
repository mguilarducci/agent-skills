---
name: implementation-orchestrator-claude
description: Claude Code implementation orchestrator for herdr-subagent; runs herdr-implement-spec for a spec issue and dispatches its own Herdr subagents. Add your repo's test command to --allowedTools.
command: claude --add-dir .. --allowedTools 'Bash(git:*)' 'Bash(gh:*)' 'Bash(hc:*)' 'Bash(herdr-subagent:*)' 'Bash(pr-watch:*)' 'Skill' 'Agent' 'Read' 'Edit' 'Write'
---
