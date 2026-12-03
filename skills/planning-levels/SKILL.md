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

## Charting from a brief

`/wayfinder #<n>. Level: <level>. …` names an issue. Read its labels before announcing the level:

- **`wayfinder:map`**: work that map.
- **`level:<x>`**: it is a brief. Check, in this order:
  1. `<x>` differs from the invocation's `Level:`: create nothing and announce no level. Print only `#<n> is a level:<x> brief, not <level>. Next: \`/wayfinder #<n>. Level: <x>. Load planning-levels first.\`` and end.
  2. The brief has a `Map:` line with a link: work that map. Never chart a second map for one brief.
  3. Otherwise chart a new map for the brief at that level, following the level's reference.

Right after creating the map, edit the brief's header, and nothing else in the brief:

```markdown
Level: <x>
Charted by: <unchanged>
Map: <link to the new map>
Next: `/wayfinder #<map>`
```

When charting finds no fog, there is no map: the `Map:` line reads `none (no fog; charted in conversation)`, and the pilot chooses between running the level's successor in this session or in another.

## Working a map: the map-cleared check

After loading the map, check:
- the map has no open child tickets (claimed or blocked tickets count as open);
- **Not yet specified** is empty;
- when the map's `Parent:` is a brief, the brief has no `[MISSING: …]`.

When all hold, the map is cleared. Do not pick a ticket. Print this message, with the successor named in the level's reference, and end the session:

```text
Map cleared: <map link>. Review *Decisions so far*. Next: `<successor> #<map number>`.
```

## Reference index

| Level or topic | Reference | Successor when the map clears |
|---|---|---|
| direction | [references/direction.md](references/direction.md) | `/to-initiatives` |
| initiative | [references/initiative.md](references/initiative.md) | `/to-projects` |
| project | [references/project.md](references/project.md) (brief only so far) | `/to-issues` |
| prioritization (every level) | `references/prioritization.md` (may not exist yet) | |
