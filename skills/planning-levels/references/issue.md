# Issue (level)

An issue (level) is one slice of a project that fits one grilling session and one spec, below the project, like Linear's parent issue (ISS-12). On GitHub, it is an issue labelled `level:issue`, a native sub-issue of its project, whose body is its brief.

This reference has only the brief, which `/to-issues` writes. The issue level has no map: after the brief, the pilot runs the existing flow `/grill-me` → `/to-spec` → `/to-tickets`, which planning-levels does not govern.

## Brief

`/to-issues` writes each issue from this template. The title names the outcome, not an activity ("Action items are read from a notes file", not "Parser" or "Build the parser").

```markdown
Level: issue
Charted by: <link to the project map, or "none (no fog; charted in conversation)">
Next: `/grill-me #<this issue>`

## Why

<How this issue serves the project's outcome. Why it sits at this place in the order.>

## What

<The issue's outcome. Done when: <the definition of done>.>

## Boundaries

<What this issue does not cover, and for each part the sibling issue that owns it, or "no issue" when it is outside the project.>

<details>
<summary>Agent detail</summary>

<Links to the map's decisions this brief came from. Each technical decision this issue depends on: its link and a one-line gist. Pilot constraints from the map's Notes. The `Pushed down to issue level:` lines this issue owns, word for word.>

</details>
```

There are exactly these three header lines and these three sections. The `Next:` line is always `/grill-me #<this issue>`. The brief has no size and no date.

Fill every slot from the input. A slot the input does not answer gets `[MISSING: <what is missing>]` in its place; never invent the content.

## Rules (based on the Linear Method)

- **ISS-12.** Use a parent issue with sub-issues when the work is too big for one issue but too small for a project. [source](https://linear.app/docs/parent-and-sub-issues#overview)

Note: Linear gives a definition of done to projects (PRJ-7), not to issues. Here each issue (level) carries one too, decided on the project map.

## Brief done when

1. The title names the outcome.
2. **Why** ties the issue to the project's outcome and says why it sits at its place in the order.
3. **What** has the outcome and the definition of done.
4. **Boundaries** says what is out and who owns each part: a sibling issue, or no issue.
5. The brief is about 200 words (the `<details>` block not counted) and says what and why, never how.
6. The three header lines are present.
