---
name: watcher-claude
description: Claude Code on Haiku that watches one PR with the pr-watcher skill and reports every change; read-only
command: claude --model haiku --effort low --allowedTools 'Bash(pr-watch watch:*)' 'Bash(pr-watch snapshot:*)' 'Bash(gh pr view:*)' 'Bash(gh pr checks:*)' 'Bash(hc send:*)' 'Bash(hc label:*)'
---
