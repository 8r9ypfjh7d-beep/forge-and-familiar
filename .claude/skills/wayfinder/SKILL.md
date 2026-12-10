---
name: wayfinder
description: Plan a piece of work too big and foggy for one session as a map of decision tickets in plans/maps/, resolving one per session until the way is clear, then hand off to to-spec. Fused from Matt Pocock's wayfinder with the kit's plans/, VISION and ROADMAP.
disable-model-invocation: true
---

# Wayfinder

**Fused** from Matt Pocock's `wayfinder` (MIT, plugin 1.3.2) with this kit's
`plans/` tracker, `/vision` and `/roadmap`. Matt's method, relocated: the map
lives in the project, beside the plans, instead of an issue tracker.

A loose idea has arrived, too big for one session and wrapped in fog: the way
from here to the **destination** cannot be seen yet. Wayfinding finds that way.
It does not charge at the destination.

## Plan, don't do

Each ticket resolves a **decision**, not a slice of the build. The map is done
when nothing is left to decide. The pull to start building is usually the sign
you have reached the edge of the map and it is time to hand off. The map's
Notes may say otherwise for one effort; without that, produce decisions.

## Where it lives

- **Map**: `plans/maps/<effort>/map.md`.
- **Tickets**: `plans/maps/<effort>/NN-<slug>.md`, numbered from `01`, each with
  `Type:` (`research` | `prototype` | `grilling` | `task`), `Status:`
  (`open` | `claimed` | `resolved`) and `Blocked by: NN, NN` lines at the top,
  then `## Question`.
- **Frontier**: tickets that are open, unclaimed, and whose blockers are all
  resolved. Lowest number first.
- **Claim**: set `Status: claimed` and save before any work. If another session
  or machine may work the map, commit and push the claim first.
- **Resolve**: append `## Answer`, set `Status: resolved`, add one line to the
  map's Decisions so far.

A sub-folder of `plans/` on purpose: `/execute` never runs it, the doc audit
skips it, and it sits next to the plan it will become.

Refer to tickets and the map **by title** in everything the user reads, never by
bare number.

## The map body

```markdown
# <effort> — map

## Destination
<what the end looks like: a plan to build, a decision to lock, a change to make>

## Notes
<domain; skills every session should call; standing preferences>

## Decisions so far
- [<ticket title>](NN-slug.md): <one-line gist of the answer>

## Not yet specified
<fog: questions you can see coming but cannot yet state sharply>

## Out of scope
<work ruled beyond the destination, with why>
```

The map is an **index**: a decision lives in its ticket, and the map only gists
it and links. A question goes in a ticket when you can state it sharply now
(even if blocked); in Not yet specified when you cannot yet.

## Ticket types

- **research** (AFK): a subagent, fresh context, calls the Skill tool with
  `research`; findings saved as `plans/maps/<effort>/research/NN-<slug>.md`.
- **prototype** (with the user): call the Skill tool with `prototype`; link the
  prototype from the ticket.
- **grilling** (with the user, the default): call the Skill tool with `grilling`
  and `domain-modeling`. Never answer the user's side yourself.
- **task**: manual work a decision waits on. Do it if you can; otherwise give
  the user an exact checklist (`wizard` if it is a setup). Record what was done
  and any facts later tickets need, never a secret's value.

## Chart the map

1. **Name the destination**: `grilling` + `domain-modeling`. Read `VISION.md`
   first; a destination that would change what the project is for goes to the
   user as a `/vision` question.
2. **Map the frontier**: grill breadth-first across the whole space. If no fog
   appears and the work fits one session, you need no map: say so and offer
   `/new-plan`.
3. **Write the map**, then the tickets you can state now, then a second pass for
   the `Blocked by:` lines.
4. **Start the research tickets** in parallel subagents.
5. Stop. Charting is one session's work.

## Work the map

One ticket per session (research tickets excepted).

1. Load the map, not every ticket.
2. Take the named ticket, or the first on the frontier. Claim it.
3. Resolve it as its `Type:` says; open related tickets only as needed.
4. Record the answer, resolve, add the gist to Decisions so far.
5. Add tickets the answer surfaced; turn fog that is now sharp into tickets and
   remove it from Not yet specified; close tickets now beyond the destination
   into Out of scope.

## When the way is clear

Hand off, do not build: call the Skill tool with `to-spec` to collapse the
map's decisions into a plan file in `plans/`, then `to-tickets` for its stages,
then `/roadmap` if its order matters and `implement` to build it. Decisions
about what the project is FOR also go to `VISION.md` through `/vision`. Leave the
map folder as the record of why.
