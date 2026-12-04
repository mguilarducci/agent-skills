# Project

A project is one concrete feature that serves its initiative's outcome, below the initiative. Based on the Linear Method, projects are how an initiative's goal turns into work. On GitHub, a project is an issue labelled `level:project`, a native sub-issue of its initiative, whose body is its brief.

This reference has two halves: the brief, which `/to-projects` writes, and the project map, which `/wayfinder #<project>` charts from the brief to find its issues (level).

## Brief

`/to-projects` writes each project issue from this template. The title names the outcome, not an activity ("Meeting notes become GitHub issues", not "Markdown import" or "Build the importer").

```markdown
Level: project
Charted by: <link to the initiative map, or "none (no fog; charted in conversation)">
Next: `/wayfinder #<this issue>. Level: project. Load planning-levels first.`

## Why

<How this project serves the initiative's outcome. Why it sits at this place in the order.>

## What

<The project's outcome. Done when: <the definition of done>. Size: <people and weeks>, or its split into stages.>

## Boundaries

<What this project does not cover, and for each part the sibling project that owns it, or "no project" when it is outside the initiative.>

<details>
<summary>Agent detail</summary>

<Links to the map's decisions this brief came from. Pilot constraints from the map's Notes. The `Pushed down to …` lines this project owns, word for word.>

</details>
```

There are exactly these three header lines and these three sections. The brief has no date: planning levels set no dates.

When the project map is charted, a `Map:` line is added below `Charted by:` and `Next:` changes (see "Charting from a brief" in `SKILL.md`).

Fill every slot from the input. A slot the input does not answer gets `[MISSING: <what is missing>]` in its place; never invent the content.

## Rules (based on the Linear Method)

- **PRJ-2.** Tie every project directly to a goal. [source](https://linear.app/method/introduction#connect-daily-work-to-larger-goals-with-projects)
- **PRJ-5.** Scope a project so 1–3 people can finish it in 1–3 weeks; if it cannot be scoped down, split it into stages. [source](https://linear.app/method/scope-projects)
- **PRJ-7.** Give every project a clear outcome and an obvious definition of done. Avoid open-ended projects. [source](https://linear.app/docs/projects#faq)

Notes on divergence: Linear also gives every project an end date (PRJ-7, PRJ-8); here no planning level sets dates. Linear's project spec records the how, with key technical decisions, in 1–2 pages (PRJ-9, PRJ-10); here the brief says what and why only, and the project map's *Decisions so far* plays the role of the project spec.

## Brief done when

1. The title names the outcome.
2. **Why** ties the project to the initiative's outcome and says why it sits at its place in the order.
3. **What** has the outcome, the definition of done, and a size within PRJ-5 or a split into stages.
4. **Boundaries** says what is out and who owns each part: a sibling project, or no project.
5. The brief is about 200 words (the `<details>` block not counted) and says what and why, never how.
6. The three header lines are present.

A brief may still carry `[MISSING: …]` when the pilot approved it that way. The project map fills it.

## Project map

### Title, Notes, Destination

Title the map `Issues for <brief title>`. Its only label is `wayfinder:map`; it is not a sub-issue of the brief.

The four fixed Notes lines are `Level: project` and `Parent: <link to the brief>`, then the usual two. Below them, copy every pilot constraint from the brief's `<details>` block: they bind this map and the issues below.

Write the Destination from this template:

```markdown
The set of issues for <brief title>: which issues exist, the outcome and definition of done of each, the boundaries between them, their order, and the technical decisions more than one of them depends on. The brief has no [MISSING]. Ready for `/to-issues`.
```

### What to load

- The brief, in full.
- The initiative map (the brief's `Charted by:`): its *Decisions so far* and *Notes* only. Open one of its closed tickets only when a line needs more detail. The direction map is not loaded: its constraints came down through the Notes.
- A sibling project: only its title and **Boundaries**, only when a boundary is in doubt. Siblings are listed in the initiative map's `Projects:` line.

### What is given

This map treats as given: every decision on the initiative map, and the brief's Why, What and Boundaries. The only part of the brief it changes is a `[MISSING: …]` slot.

When the pilot or a ticket wants to change a given decision (merge projects, change the outcome, move a boundary), this map edits nothing above it: not the brief, not a sibling, not the initiative map. Tell the pilot in one line that this changes the initiative and is decided there, not here. Then carry on with the map as it stands.

| Rationalization | Reality |
|---|---|
| "The pilot asked for it explicitly." | The pilot can still ask; the change is made at the initiative level, where its effect on every sibling is visible. |
| "It's a small edit to the brief." | A brief edit outside a `[MISSING]` slot reopens a decision the pilot approved in `/to-projects`. |

A conflict with a sibling's Boundaries becomes a grilling ticket on this map, about this project's side only.

### Charting

Sort the brief's `<details>` content at charting:

- Each `[MISSING: …]` in the brief becomes one `wayfinder:grilling` ticket. The session that resolves it replaces that slot in the brief with the answer, and nothing else.
- A question pushed down to the project level goes to **Not yet specified**, or becomes a ticket when it is already sharp.
- A question pushed down to the issue level goes to **Out of scope** as `Pushed down to issue level: <question>`. `/to-issues` carries it further.

### What this map decides

An issue (level) is a slice of the project that fits one grilling session and one spec, like Linear's parent issue (ISS-12). Its tickets come later, from `/to-tickets`.

Every ticket asks about one of these:

1. **Which issues exist.** Each is a slice that serves the project's outcome.
2. **The outcome and definition of done of each.**
3. **The boundaries between them.**
4. **Their order.**
5. **The technical decisions more than one issue depends on** (stack, framework, architecture, data model, authentication). This map is the project spec (PRJ-9, PRJ-10): the decision is made once here, so the issues do not each make it.

The split into issues is decided here, on a ticket; `/to-issues` only writes the briefs.

When the split has a single issue, that issue is the whole project: say so to the pilot in the chat (ISS-14) and let the pilot decide. A split into two or more issues gets no such warning.

### What this map pushes down

- A question only one issue depends on (an exact syntax, a message's wording, one command's flags): one line in **Out of scope**, `Pushed down to issue level: <question>`.
- A technical question more than one issue depends on is never pushed down, even when it looks like an implementation detail. It is a ticket here.
- Research tickets may study technology (libraries, APIs, feasibility, data model) to decide one of the five things above.

| Rationalization | Reality |
|---|---|
| "The framework is an implementation detail; each spec can pick." | Every issue builds on it. Pushed down, each spec decides it again, and they disagree. |
| "The split into issues is `/to-issues`'s job." | `/to-issues` turns decided issues into briefs. Which issues exist is decided on this map. |

One layer only: the map finds issues, never tickets or sub-issues. When the project looks too big for PRJ-5, say so to the pilot in the chat and let the pilot decide.

### Rules (based on the Linear Method)

- **PRJ-5.** Scope a project so 1–3 people can finish it in 1–3 weeks; if it cannot be scoped down, split it into stages. [source](https://linear.app/method/scope-projects)
- **PRJ-9.** Keep the spec short, and use it to tell the team the why, what and how of the project. [source](https://linear.app/method/introduction#write-project-specs)
- **PRJ-10.** The project spec records the key product and technical decisions. [source](https://linear.app/now/how-we-run-projects-at-linear#how-do-you-go-from-the-exploratory-phase-to-writing-project-specs)
- **ISS-12.** Use a parent issue with sub-issues when the work is too big for one issue but too small for a project. [source](https://linear.app/docs/parent-and-sub-issues#overview)
- **ISS-14.** Convert a parent issue into a project once it grows too large. [source](https://linear.app/docs/parent-and-sub-issues#turn-issues-into-projects)

### Done when

The map has no open ticket, **Not yet specified** is empty, the brief has no `[MISSING: …]`, and **Decisions so far** names every issue with its outcome, its definition of done, its boundaries and its place in the order, and every technical decision more than one issue depends on.

### Handoff

| Field | Value |
|---|---|
| Entry | The pilot runs `/wayfinder #<project>. Level: project. Load planning-levels first.` |
| Read first | `planning-levels`, this reference, the brief, the initiative map's index, the prioritization reference if it exists |
| Do not reopen | The initiative map's decisions; the brief, except its `[MISSING]` slots |
| Approval gate | Wayfinder's own |
| Artifact header | The map's Notes; the brief's `Map:` and `Next:` lines |
| Successor | `/to-issues #<map>` |
| Handoff message | The map-cleared message in `SKILL.md` |
| Pilot choices | Only when the project has no fog: continue in this session or open another |
| Announce | `Level: project.` |
