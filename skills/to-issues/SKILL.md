---
name: to-issues
description: Use when a project map has cleared, or wayfinder found no fog at the project level, and its issues (level) must become GitHub issues with briefs under the project.
disable-model-invocation: true
---

# To issues

Your first line to the pilot is exactly: `/to-issues: turning the project into issue briefs.`

First load the `planning-levels` skill and read its `references/issue.md`: it holds the brief template and the brief's Done when. The project map's Done when is in `references/project.md`. The issue tracker conventions are in the repo's tracker doc.

`/to-issues` only creates the briefs. What comes after each brief (`/grill-me`, `/to-spec`, `/to-tickets`) is the pilot's next step, not this skill's.

## 1. Find the input

- **A project map number was given** (`/to-issues #<map>`): fetch the map, its child tickets, and the project brief named by the map's `Parent:`. The issues come from the map's *Decisions so far*; open a closed ticket when a line needs more detail.
- **A project brief number was given** (a `level:project` issue): use the map its `Map:` line links to, as above. When `Map:` reads `none (no fog; charted in conversation)`, take the next case.
- **No map, and this session's wayfinder found no fog** (the project brief reads `Map: none (no fog; charted in conversation)`): the input is this conversation, and the project is the brief it charted. Every brief gets `Charted by: none (no fog; charted in conversation)`, and step 5 has no map to update.
- **Any other issue** (a map whose `Level:` is not `project`, an initiative, a ticket): create nothing. Print `#<n> is not a project map. /to-issues takes a project map: \`/to-issues #<project map>\`.`, naming the project map when you can find it, and end.

## 2. Gate: is the map cleared?

The map is cleared when all six hold:

- it has no open child ticket (claimed or blocked tickets count as open);
- **Not yet specified** is empty;
- the map is open;
- its Notes have no `Issues:` line;
- the project brief has no `[MISSING: …]`;
- **Decisions so far** names every issue with its outcome, its definition of done, its boundaries and its place in the order, and every technical decision more than one issue depends on; and **Out of scope** pushes none of these down.

With a conversation as input, only the `[MISSING]` condition applies.

When any condition fails, create nothing and edit nothing, the project brief included. Print the matching message and end:

- Open tickets, a non-empty Not yet specified, a `[MISSING]` in the brief, or a gap in Decisions so far:
  `Map not cleared: <map link>. Still open: <each open ticket, Not yet specified item, [MISSING] slot, or missing decision, with its link>. Next: \`/wayfinder #<map>\`.`
- Map closed or `Issues:` present:
  `Issues already created from <map link>: <links from the Issues: line>.`

Only a wayfinder session resolves a map ticket, fills a `[MISSING]` slot, or decides a missing item. The gate still fails when the pilot says the answer is obvious, trivial, or already decided on a closed ticket.

| Rationalization | Reality |
|---|---|
| "The ticket is basically decided." | The answer goes on that ticket through `/wayfinder #<map>`, then `/to-issues` runs again. |
| "The pilot gave me the missing definition of done; I'd only write it down." | Writing it down is deciding it. It is decided on the map, where the map's checks run. |
| "The technical choice is an implementation detail each issue can pick." | A technical decision more than one issue depends on is made on the map. Pushed down, the gate fails. |

## 3. Draft and show the list

Draft one brief per issue from the template in `references/issue.md`, in the order the map decided. Each slot comes from the input; a slot the input does not answer gets `[MISSING: <what is missing>]`, and the issue stays on the list.

Fill each brief's `<details>` from the map:

- **Technical decisions.** For each decision in *Decisions so far* that is not the split itself: its link and a one-line gist, in every brief whose issue depends on it. The map says which issues depend on a decision when the decision names them, or when an issue's boundaries say it owns the decision's subject (the issue that "owns the GitHub calls and auth" depends on the auth decision). When neither says, put it in every brief. A decision is given: it never becomes a `[MISSING]`.
- **Pilot constraints.** Every pilot constraint in the map's Notes, in every brief.
- **Pushed-down lines.** Each line of the map's **Out of scope** that starts `Pushed down to issue level:`, word for word: in one issue when it is about that issue's subject, in each issue when it applies to all of them. When you cannot tell which issues it applies to, put it in the closest issue as `[MISSING: which issues own "<question>"]`.

Show the pilot one table, in order, and ask for approval:

| # | Title | What | Depends on | Missing |
|---|---|---|---|---|

Below the table, list where each pushed-down line went: one issue, several, or `[MISSING]`. "Depends on" lists only real dependencies: B cannot start until A exists. A place in the order alone is not a dependency.

Iterate on the pilot's changes until they approve. Approval covers the list as shown, `[MISSING: …]` markers included: they stay in the created issues.

A change the pilot asks for that is a new decision (a library, a boundary, the split, a definition of done) is not written into a brief. Tell the pilot in one line where it is decided: on the map (`/wayfinder #<map>`) when more than one issue depends on it, otherwise in that issue's `/grill-me`. A date is recorded nowhere: no planning level sets dates. Tickets are not created here: they come from `/to-tickets` after the issue's spec.

## 4. Create the issues

After approval, in order:

1. Create the label `level:issue` if it does not exist.
2. Create one issue per brief, in the decided order, as a native sub-issue of the project brief: the brief as its body, label `level:issue` only, no triage label. Its `Next:` line still reads `` `/grill-me #<this issue>` ``.
3. Edit each new issue's body: replace `#<this issue>` with the number GitHub returned. The number exists only after creation.
4. Add a native blocking link for each real dependency from the table.

## 5. Update and close the map

Skip this step when the input was a conversation.

1. Add to the map's `## Notes`, below the existing lines: `- Issues: #a, #b (in order)`.
2. Comment on the map: `Issues created: #a, #b (in order).`
3. Close the map. Its destination, the set of issues, is reached.

## 6. Update the project brief

Replace the brief's `Next:` line, and nothing else in the brief, with:

```markdown
Next: issues created (#a, #b). Work them in order.
```

The project stays open.

## 7. Handoff

End with this message and nothing after it:

```text
Issues created: #a, #b (in order). Review them. Next: `/grill-me #a`.
```
