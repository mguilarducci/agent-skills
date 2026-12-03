# Planning levels follow the Linear Method

A loose product idea is planned in levels taken from the Linear Method: direction → initiative → project → issue (level), then spec and tickets. Each level below the direction has a **brief**, a GitHub issue labelled `level:<level>`. The briefs form a native sub-issue hierarchy: a project is a sub-issue of its initiative, an issue (level) a sub-issue of its project. The wayfinder **maps** that plan each level stay outside that hierarchy and attach by reference: the map's Notes name its brief in `Parent:`, and the brief names its map in `Map:` and the map it came from in `Charted by:`.

Wayfinder finds a map's frontier by listing the map's open sub-issues. If briefs were sub-issues of the map that created them, every open project brief would show up as an open ticket on the initiative map: the map would never clear, and a session would try to work a brief as if it were a decision ticket. Keeping maps out of the hierarchy keeps the frontier to decision tickets only, while the hierarchy GitHub shows is the plan itself: initiative, its projects, their issues.

## Considered options

- Briefs as sub-issues of the map that created them: one tree, but it breaks wayfinder's frontier query, and the brief's real parent (the initiative) is lost.
- No native links, references only: nothing breaks, but GitHub shows no hierarchy and progress does not roll up.

## Consequences

- A map is never a sub-issue, and a brief is never a sub-issue of a map. `/to-projects` creates projects as sub-issues of the initiative, not of the initiative map.
- Following the plan from a map means reading its `Parent:` line; from a brief, its `Map:` and `Charted by:` lines. Those lines are written by `planning-levels`, `/to-initiatives` and `/to-projects`, and nothing else checks them.
- Wayfinder itself is unchanged.
- Rules are taken from the Linear Method's own pages (`docs/research/linear-method.md`), with each divergence noted in the level's reference.
