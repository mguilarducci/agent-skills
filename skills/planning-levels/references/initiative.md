# Initiative

An initiative is one bet with a measurable outcome, below the direction. Based on the Linear Method, the set of initiatives is the direction. On GitHub, an initiative is an issue labelled `level:initiative`, with no parent, whose body is its brief.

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
