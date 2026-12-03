---
name: to-initiatives
description: Use when a direction map has cleared, or wayfinder found no fog at the direction level, and its initiatives must become GitHub issues with briefs.
disable-model-invocation: true
---

# To initiatives

Announce at start: `/to-initiatives: turning the direction into initiative issues.`

First load the `planning-levels` skill and read its `references/initiative.md`: it holds the brief template and the brief's Done when. The issue tracker conventions are in the repo's tracker doc.

## 1. Find the input

- **A map number was given** (`/to-initiatives #<map>`): fetch the map and its child tickets. The initiatives come from the map's *Decisions so far*; open a closed ticket when a line needs more detail.
- **No map number, and this session's wayfinder found no fog**: the input is this conversation. Every brief gets `Charted by: none (no fog; charted in conversation)`, and step 5 has no map to update.

## 2. Gate: is the map cleared?

The map is cleared when all five hold:

- it has no open child ticket (claimed or blocked tickets count as open);
- **Not yet specified** is empty;
- the map is open;
- its Notes have no `Initiatives:` line;
- **Decisions so far** names every initiative with its measurable outcome, its boundaries and its place in the order, and **Out of scope** pushes none of these down.

When any condition fails, create nothing and edit nothing. Print the matching message and end:

- Open tickets, a non-empty Not yet specified, or a gap in Decisions so far:
  `Map not cleared: <map link>. Still open: <each open ticket, Not yet specified item, or missing decision, with its link>. Next: \`/wayfinder #<map>\`.`
- Map closed or `Initiatives:` present:
  `Initiatives already created from <map link>: <links from the Initiatives: line>.`

Only a wayfinder session resolves a map ticket. When the pilot says an open ticket is "basically decided" or "trivial", the gate still fails: the answer goes on that ticket through `/wayfinder #<map>`, then `/to-initiatives` runs again.

## 3. Draft and show the list

Draft one brief per initiative from the template in `references/initiative.md`, in the order the input decided. Each slot comes from the input; a slot the input does not answer gets `[MISSING: <what is missing>]`, and the initiative stays on the list.

Show the pilot one table, in order, and ask for approval:

| # | Title | What | Depends on | Missing |
|---|---|---|---|---|

"Depends on" lists only real dependencies: B cannot start until A exists. A place in the order alone is not a dependency.

Iterate on the pilot's changes until they approve. Approval covers the list as shown, `[MISSING: …]` markers included: they stay in the created issues.

## 4. Create the issues

After approval, in order:

1. Create the label `level:initiative` if it does not exist.
2. Create one issue per initiative, in the decided order: the brief as its body, label `level:initiative` only, no parent, no triage label. Its `Next:` line still reads `#<this issue>`.
3. Edit each new issue's body: replace `#<this issue>` with the number GitHub returned. The number exists only after creation.
4. Add a native blocking link for each real dependency from the table.

## 5. Update and close the map

Skip this step when the input was a conversation.

1. Add to the map's `## Notes`, below the existing lines: `- Initiatives: #a, #b, #c (in order)`.
2. Comment on the map: `Initiatives created: #a, #b, #c (in order).`
3. Close the map. Its destination, the set of initiatives, is reached.

## 6. Handoff

End with this message and nothing after it:

```text
Initiatives created: #a, #b, #c (in order). Review them. Next: `/wayfinder #a. Level: initiative. Load planning-levels first.`
```
