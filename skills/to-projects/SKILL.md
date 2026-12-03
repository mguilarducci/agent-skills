---
name: to-projects
description: Use when an initiative map has cleared, or wayfinder found no fog at the initiative level, and its projects must become GitHub issues with briefs under the initiative.
disable-model-invocation: true
---

# To projects

Announce at start: `/to-projects: turning the initiative into project issues.`

First load the `planning-levels` skill and read its `references/project.md`: it holds the brief template and the brief's Done when. The issue tracker conventions are in the repo's tracker doc.

## 1. Find the input

- **A map number was given** (`/to-projects #<map>`): fetch the map, its child tickets, and the initiative brief named by the map's `Parent:`. The projects come from the map's *Decisions so far*; open a closed ticket when a line needs more detail.
- **No map number, and this session's wayfinder found no fog** (the initiative brief reads `Map: none (no fog; charted in conversation)`): the input is this conversation, and the initiative is the brief it charted. Every brief gets `Charted by: none (no fog; charted in conversation)`, and step 5 has no map to update.

## 2. Gate: is the map cleared?

The map is cleared when all six hold:

- it has no open child ticket (claimed or blocked tickets count as open);
- **Not yet specified** is empty;
- the map is open;
- its Notes have no `Projects:` line;
- the initiative brief has no `[MISSING: …]`;
- **Decisions so far** names every project with its outcome, its definition of done, its boundaries, its place in the order, and its size or split into stages, and **Out of scope** pushes none of these down.

With a conversation as input, only the `[MISSING]` condition applies.

When any condition fails, create nothing and edit nothing, the initiative brief included. Print the matching message and end:

- Open tickets, a non-empty Not yet specified, a `[MISSING]` in the brief, or a gap in Decisions so far:
  `Map not cleared: <map link>. Still open: <each open ticket, Not yet specified item, [MISSING] slot, or missing decision, with its link>. Next: \`/wayfinder #<map>\`.`
- Map closed or `Projects:` present:
  `Projects already created from <map link>: <links from the Projects: line>.`

Only a wayfinder session resolves a map ticket, fills a `[MISSING]` slot, or decides a missing item. The gate still fails when the pilot says the answer is obvious, trivial, or already decided on a closed ticket.

| Rationalization | Reality |
|---|---|
| "The ticket is basically decided." | The answer goes on that ticket through `/wayfinder #<map>`, then `/to-projects` runs again. |
| "A closed ticket already answers the `[MISSING]`; I'd only copy it." | Copying is filling the slot. The wayfinder session that resolved it missed that step; it is redone there, where the map's checks run. |
| "The pilot told me to fill it and move on." | The pilot can run `/wayfinder #<map>` now; it is one short session. |

## 3. Draft and show the list

Draft one brief per project from the template in `references/project.md`, in the order the input decided. Each slot comes from the input; a slot the input does not answer gets `[MISSING: <what is missing>]`, and the project stays on the list.

Copy each line of the map's **Out of scope** that starts `Pushed down to project level:` or `Pushed down to issue level:` word for word into the `<details>` of every project it applies to: one project when it is about that project's subject, each project when it applies to all of them. When you cannot tell which projects it applies to, put it in the closest project as `[MISSING: which projects own "<question>"]`.

Show the pilot one table, in order, and ask for approval:

| # | Title | What | Size | Depends on | Missing |
|---|---|---|---|---|---|

Below the table, list where each pushed-down line went: one project, several, or `[MISSING]`. "Depends on" lists only real dependencies: B cannot start until A exists. A place in the order alone is not a dependency.

Iterate on the pilot's changes until they approve. Approval covers the list as shown, `[MISSING: …]` markers included: they stay in the created issues.

## 4. Create the issues

After approval, in order:

1. Create the label `level:project` if it does not exist.
2. Create one issue per project, in the decided order, as a native sub-issue of the initiative: the brief as its body, label `level:project` only, no triage label. Its `Next:` line still reads `#<this issue>`.
3. Edit each new issue's body: replace `#<this issue>` with the number GitHub returned. The number exists only after creation.
4. Add a native blocking link for each real dependency from the table.

## 5. Update and close the map

Skip this step when the input was a conversation.

1. Add to the map's `## Notes`, below the existing lines: `- Projects: #a, #b (in order)`.
2. Comment on the map: `Projects created: #a, #b (in order).`
3. Close the map. Its destination, the set of projects, is reached.

## 6. Update the initiative brief

Replace the brief's `Next:` line, and nothing else in the brief, with:

```markdown
Next: projects created (#a, #b). Work them in order.
```

The initiative stays open.

## 7. Handoff

End with this message and nothing after it:

```text
Projects created: #a, #b (in order). Review them. Next: `/wayfinder #a. Level: project. Load planning-levels first.`
```
