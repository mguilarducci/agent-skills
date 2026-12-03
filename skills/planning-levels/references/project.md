# Project

A project is one concrete feature that serves its initiative's outcome, below the initiative. Based on the Linear Method, projects are how an initiative's goal turns into work. On GitHub, a project is an issue labelled `level:project`, a native sub-issue of its initiative, whose body is its brief.

This reference has the brief, which `/to-projects` writes. The project map, which `/wayfinder #<project>` charts to find its issues, is not written yet.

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

There are exactly these three header lines and these three sections. The brief has no date: dates are decided below the project level.

Fill every slot from the input. A slot the input does not answer gets `[MISSING: <what is missing>]` in its place; never invent the content.

## Rules (based on the Linear Method)

- **PRJ-2.** Tie every project directly to a goal. [source](https://linear.app/method/introduction#connect-daily-work-to-larger-goals-with-projects)
- **PRJ-5.** Scope a project so 1–3 people can finish it in 1–3 weeks; if it cannot be scoped down, split it into stages. [source](https://linear.app/method/scope-projects)
- **PRJ-7.** Give every project a clear outcome and an obvious definition of done. Avoid open-ended projects. [source](https://linear.app/docs/projects#faq)

Notes on divergence: Linear also gives every project an end date (PRJ-7, PRJ-8); here dates are left out of the brief. Linear's project spec records the how, with key technical decisions, in 1–2 pages (PRJ-9, PRJ-10); here the brief says what and why only, and the how is decided on the project map and in the spec.

## Brief done when

1. The title names the outcome.
2. **Why** ties the project to the initiative's outcome and says why it sits at its place in the order.
3. **What** has the outcome, the definition of done, and a size within PRJ-5 or a split into stages.
4. **Boundaries** says what is out and who owns each part: a sibling project, or no project.
5. The brief is about 200 words (the `<details>` block not counted) and says what and why, never how.
6. The three header lines are present.

A brief may still carry `[MISSING: …]` when the pilot approved it that way. The project map fills it.
