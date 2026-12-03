---
name: planning-levels
description: Use when a loose product idea is being charted with wayfinder at a planning level (an invocation naming "Level: direction" or "planning-levels"), or when working a wayfinder map whose Notes name planning-levels.
---

# Planning levels

Planning levels, based on the Linear Method. Each level is a wayfinder map with its own rules. The level's reference says what the map is for, what it decides, and what comes after it.

## Every session on a map at a level

1. **Find the level.** When charting, it is the `Level:` in the invocation. Otherwise it is the `Level:` line in the map's Notes.
2. **Announce it.** Your first line to the pilot is `Level: <level>.`
3. **Read the references.** Read the level's reference from the index below. Also read `references/prioritization.md` if it exists. If it does not exist, carry on without it.
4. **Apply the reference.** It governs the Destination, every ticket you create, and every change you make to the map.

## Charting: the map's Notes

The `## Notes` section starts with these four lines, filled in. Anything else about the effort goes below them.

```markdown
- Level: <level>
- Parent: <none, or the link to the parent map>
- Skills every session should consult: planning-levels
- Standing preferences: tickets only for the frontier; everything else stays in Not yet specified.
```

These lines are how a later session, invoked only with `/wayfinder #<map>`, finds this skill and the level's rules.

Write the `## Destination` from the template in the level's reference.

## Working a map: the map-cleared check

After loading the map, check two things:
- the map has no open child tickets (claimed or blocked tickets count as open);
- **Not yet specified** is empty.

When both hold, the map is cleared. Do not pick a ticket. Print this message, with the successor named in the level's reference, and end the session:

```text
Map cleared: <map link>. Review *Decisions so far*. Next: `<successor> #<map number>`.
```

## Reference index

| Level or topic | Reference | Successor when the map clears |
|---|---|---|
| direction | [references/direction.md](references/direction.md) | `/to-initiatives` |
| initiative | [references/initiative.md](references/initiative.md) (brief only so far) | |
| prioritization (every level) | `references/prioritization.md` (may not exist yet) | |
