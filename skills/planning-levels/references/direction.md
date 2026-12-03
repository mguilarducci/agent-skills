# Direction

The direction level is the root map: the first map charted from a loose product idea. Based on the Linear Method, the direction is the set of initiatives. It is not a separate document. This map finds those initiatives.

## Destination

Write the map's Destination from this template:

```markdown
The set of initiatives for <the idea>: which initiatives exist, the measurable outcome of each, the boundaries between them, and their order. Ready for `/to-initiatives`.
```

## What this map decides

Every ticket on this map asks a question about one of these four things:

1. **Which initiatives exist.** Each one is a bet that moves the product toward the idea.
2. **The outcome of each.** It is measurable, and it states a staged goal (see the rules).
3. **The boundaries between them.** Where one initiative ends and the next begins.
4. **Their order.** Which comes first, and why.

Good questions for tickets: "Who is the first user, and what must they be able to do?", "What outcome tells us the first initiative worked?", "Where does initiative A end and initiative B begin?", "Which initiative comes first?". Research tickets on this level look at users, the market and existing products. They do not look at technology.

## What this map pushes down

Questions about technology (stack, architecture, APIs, hosting, data model, libraries), about projects, and about owners or dates belong to lower levels. When one comes up, the pilot or a ticket raises it, so write it as one line in **Out of scope**: `Pushed down to <initiative|project|issue> level: <question>`. Do not make it a ticket.

When the pilot has already decided something on such a question (for example a stack), record it in Notes, below the four fixed lines, as a constraint for the lower levels. Then push the rest of the question down.

This map does not create initiative issues. `/to-initiatives` creates them from the cleared map, after the pilot approves.

One layer only: the map finds initiatives, never sub-initiatives. When an initiative looks too big for one, say so to the pilot in the chat and let the pilot decide.

## Rules (based on the Linear Method)

- **DIR-1.** The direction aligns everyone on the same goals, so daily decisions and the ordering of work follow from it. [source](https://linear.app/method/product-direction)
- **DIR-2.** Express the direction as a set of initiatives. Choosing them forces you to state a vision and how to build toward it. [source](https://linear.app/method/product-direction)
- **DIR-3.** For each initiative, record why it matters, so anyone can see the most important streams of work and why. [source](https://linear.app/method/product-direction)
- **DIR-4.** Set the horizon a little ahead of the team: slightly out of reach. [source](https://linear.app/method/product-direction)
- **DIR-5.** Aim for ambitious goals, leave room for unplanned work, and let plans change. [source](https://linear.app/method/introduction#set-strategic-product-initiatives)
- **DIR-6.** Keep the purpose and long-term goals in view when deciding each initiative. [source](https://linear.app/method/introduction#meaningful-direction)
- **INI-10.** Make each initiative's outcome move the product forward measurably, even without data to pick the "right" number. [source](https://linear.app/method/set-useful-goals)
- **INI-11.** Work backward from the goal to its first step, with staged goals that grow (for example 10 users, then 100 users, then $1000 MRR). [source](https://linear.app/method/set-useful-goals)

## Done when

The map has no open ticket, **Not yet specified** is empty, and **Decisions so far** names every initiative with its measurable outcome, its boundaries and its place in the order.

## Handoff

| Field | Value |
|---|---|
| Entry | The pilot runs `/wayfinder "<idea>". Level: direction. Load planning-levels first.` |
| Read first | `planning-levels`, this reference, the prioritization reference if it exists |
| Do not reopen | Nothing (this is the root) |
| Approval gate | Wayfinder's own |
| Artifact header | The map's Notes (the four fixed lines) |
| Successor | `/to-initiatives #<map>` |
| Handoff message | The map-cleared message in `SKILL.md` |
| Pilot choices | Only when the idea has no fog: continue in this session or open another |
| Announce | `Level: direction.` |
