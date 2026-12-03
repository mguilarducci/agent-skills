# Initiative

An initiative is one bet with a measurable outcome, below the direction. Based on the Linear Method, the set of initiatives is the direction. On GitHub, an initiative is an issue labelled `level:initiative`, with no parent, whose body is its brief.

This reference has two halves: the brief, which `/to-initiatives` writes, and the initiative map, which `/wayfinder #<initiative>` charts from the brief to find its projects.

## Brief

`/to-initiatives` writes each initiative issue from this template. The title names the outcome, not an activity ("Teams never lose a meeting follow-up", not "Initiative: Capture" or "Build capture").

```markdown
Level: initiative
Charted by: <link to the direction map, or "none (no fog; charted in conversation)">
Next: `/wayfinder #<this issue>. Level: initiative. Load planning-levels first.`

## Why

<The problem for the first user, and how this initiative moves the direction forward. Why it sits at this place in the order.>

## What

<The measurable outcome, then its first staged step (for example: "10 teams capture follow-ups every week; then 50").>

## Boundaries

<What this initiative does not cover, and for each part the sibling initiative that owns it, or "no initiative" when it is outside the direction.>

<details>
<summary>Agent detail</summary>

<Links to the map's decisions this brief came from. Pilot constraints from the map's Notes. Questions pushed down to lower levels.>

</details>
```

When the initiative map is charted, a `Map:` line is added below `Charted by:` and `Next:` changes (see "Charting from a brief" in `SKILL.md`).

Fill every slot from the input. A slot the input does not answer gets `[MISSING: <what is missing>]` in its place; never invent the content.

## Rules (based on the Linear Method)

- **INI-7.** The brief records the initiative's purpose, scope and context: what it should achieve and how others should understand it. [source](https://linear.app/docs/initiatives#description)
- **INI-10.** The outcome moves the product forward measurably, even without data to pick the "right" number. [source](https://linear.app/method/set-useful-goals)
- **INI-11.** Work backward from the goal to its first step, with staged goals that grow. [source](https://linear.app/method/set-useful-goals)

## Brief done when

1. The title names the outcome.
2. **Why** links the initiative to the direction and says why it sits at its place in the order.
3. **What** has a measurable outcome and its first staged step.
4. **Boundaries** says what is out and who owns each part: a sibling initiative, or no initiative.
5. The brief is about 200 words (the `<details>` block not counted) and says what and why, never how.
6. The three header lines are present.

A brief may still carry `[MISSING: …]` when the pilot approved it that way. The initiative map fills it.

## Initiative map

### Title, Notes, Destination

Title the map `Projects for <brief title>`. Its only label is `wayfinder:map`; it is not a sub-issue of the brief.

The four fixed Notes lines are `Level: initiative` and `Parent: <link to the brief>`, then the usual two. Below them, copy every pilot constraint from the brief's `<details>` block: they bind this map and the levels below.

Write the Destination from this template:

```markdown
The set of projects for <brief title>: which projects exist, the outcome and definition of done of each, the boundaries between them, and their order. The brief has no [MISSING]. Ready for `/to-projects`.
```

### What to load

- The brief, in full.
- The direction map (the brief's `Charted by:`): its *Decisions so far* and *Notes* only. Open one of its closed tickets only when a line needs more detail.
- A sibling initiative: only its title and **Boundaries**, only when a boundary is in doubt. Siblings are listed in the direction map's `Initiatives:` line.

### What is given

This map treats as given: every decision on the direction map, and the brief's Why, What and Boundaries. The only part of the brief it changes is a `[MISSING: …]` slot.

When the pilot or a ticket wants to change a given decision (merge initiatives, change the outcome, move a boundary), this map edits nothing above it: not the brief, not a sibling, not the direction map, and it closes no sibling. Tell the pilot in one line that this changes the direction and is decided on the direction map, not here. Then carry on with the map as it stands.

| Rationalization | Reality |
|---|---|
| "The pilot asked for it explicitly." | The pilot can still ask; the change is made on the direction map, where its effect on every sibling is visible. |
| "It's a small edit to the brief." | A brief edit outside a `[MISSING]` slot reopens a decision the pilot approved in `/to-initiatives`. |
| "I'll record it as a new decision ticket on the direction map." | Creating tickets on the direction map is also editing it. Raise it; don't do it. |

A conflict with a sibling's Boundaries becomes a grilling ticket on this map, about this initiative's side only.

### Charting

Sort the brief's `<details>` content at charting:

- Each `[MISSING: …]` in the brief becomes one `wayfinder:grilling` ticket. The session that resolves it replaces that slot in the brief with the answer, and nothing else.
- A question pushed down to the initiative level goes to **Not yet specified**, or becomes a ticket when it is already sharp.
- A question pushed down to the project or issue level goes to **Out of scope** as `Pushed down to <project|issue> level: <question>`. `/to-projects` carries it further.

### What this map decides

Every ticket asks about one of these:

1. **Which projects exist.** Each is a concrete feature that serves the initiative's outcome (PRJ-1, PRJ-2).
2. **The outcome and definition of done of each.** No open-ended project (PRJ-7).
3. **The boundaries between them.**
4. **Their order.**

Size each project for 1–3 people in 1–3 weeks; a project that cannot be scoped down is split into stages (PRJ-5). This is a heuristic: say when a project exceeds it, and let the pilot decide.

### What this map pushes down

Technology (stack, architecture, APIs, data model, libraries) belongs to the project level (PRJ-10), as do dates and owners. Write each as a line in **Out of scope**: `Pushed down to project level: <question>`. The exception: a technical question that changes how the initiative splits into projects becomes a ticket here. Research tickets on this level look at technical feasibility only for that reason.

One layer only: the map finds projects, never sub-projects or sub-initiatives. When the initiative looks too big for one, say so to the pilot in the chat and let the pilot decide.

### Rules (based on the Linear Method)

- **PRJ-1.** Break the goal into concrete features, and let those features become projects; expect one early project to split into several. [source](https://linear.app/now/how-we-run-projects-at-linear#let%27s-start-with-the-basics:-what-even-is-a-project)
- **PRJ-2.** Tie every project directly to a goal. [source](https://linear.app/method/introduction#connect-daily-work-to-larger-goals-with-projects)
- **PRJ-5.** Scope a project so 1–3 people can finish it in 1–3 weeks; if it cannot be scoped down, split it into stages. [source](https://linear.app/method/scope-projects)
- **PRJ-7.** Give every project a clear outcome and an obvious definition of done. Avoid open-ended projects. [source](https://linear.app/docs/projects#faq)
- **PRJ-10.** The project spec records the key product and technical decisions. [source](https://linear.app/now/how-we-run-projects-at-linear#how-do-you-go-from-the-exploratory-phase-to-writing-project-specs)

Note: Linear also says a project is work for several people over more than about two weeks ([source](https://linear.app/now/how-we-run-projects-at-linear#let%27s-start-with-the-basics:-what-even-is-a-project)), which overlaps PRJ-5 without fully agreeing. PRJ-5 is the heuristic here. Linear also gives every project an end date (PRJ-7, PRJ-8); here dates are left out of the map and the project brief.

### Done when

The map has no open ticket, **Not yet specified** is empty, the brief has no `[MISSING: …]`, and **Decisions so far** names every project with its outcome, its definition of done, its boundaries, its place in the order, and a size within PRJ-5 or its split into stages.

### Handoff

| Field | Value |
|---|---|
| Entry | The pilot runs `/wayfinder #<initiative>. Level: initiative. Load planning-levels first.` |
| Read first | `planning-levels`, this reference, the brief, the direction map's index, the prioritization reference if it exists |
| Do not reopen | The direction map's decisions; the brief, except its `[MISSING]` slots |
| Approval gate | Wayfinder's own |
| Artifact header | The map's Notes; the brief's `Map:` and `Next:` lines |
| Successor | `/to-projects #<map>` |
| Handoff message | The map-cleared message in `SKILL.md` |
| Pilot choices | Only when the initiative has no fog: continue in this session or open another |
| Announce | `Level: initiative.` |
