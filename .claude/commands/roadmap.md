---
description: Create the project's ROADMAP.md, or sync an existing one with what is really in plans/ and plans/done/.
---

Create the project's `ROADMAP.md`, or sync an existing one with what is really in `plans/` and `plans/done/`.

A roadmap is the **ordering layer over a subset of plans** — the ones whose sequence relative to each other matters. It is not an index of every plan; plans whose order is irrelevant stay unsequenced and are listed separately.

---

## Step 0 — Decide which job this is

`ROADMAP.md` lives at the **project root**, beside `CLAUDE.md` and
`architecture.md`. Never in `plans/` — that folder has a lifecycle (files
move to `done/`) and a roadmap never completes, so it would be the one
permanent resident of a queue of consumable items, and `/execute` would
try to execute it.

- File missing → **create** (Step 1).
- File present → **sync** (Step 2).

---

## Step 1 — Create

1. Read the project `CLAUDE.md`, `architecture.md` if present, every file in
   `plans/` and `plans/done/`, and any product brief the project keeps
   (`visions/`, `ideas.md`, a README).
2. Work out **what is already built, what is broken, and what is missing** —
   state it plainly, including things nobody has planned yet. A roadmap whose
   "current state" is optimistic is worse than none.
3. Work out the **dependency order**, and with it the thing that gives a
   roadmap its value: *why that order*. For each phase, one sentence on what
   it unblocks or what rework its inversion would cause. If a phase has no
   such reason, it probably does not belong in the queue — see Step 3.
4. Confirm the order with the user before writing. Sequencing is a product
   decision, not a derivation.
5. Write the file using the structure in Step 4.

## Step 2 — Sync

Do not rewrite the file. Change only what reality has changed:

- A phase whose plan file is now in `plans/done/` → status `done`.
- A plan added to `plans/` since the last sync → add it to the queue if its
  order matters, otherwise to **Unsequenced plans**. Ask if unclear.
- A renamed or moved plan file → fix the link.
- **Report drift rather than silently fixing it**: a queue row pointing at a
  plan file that no longer exists, a phase marked `done` whose plan is still
  in `plans/`, or two rows claiming the same position.
- Update "Where we are" if phases have landed — this is the section that
  rots fastest and it is the first thing a reader trusts.

Leave prose the user wrote alone unless it is now false.

---

## Step 3 — What belongs in the queue

A plan enters the queue **only when its order relative to other plans is
load-bearing** — it blocks something, or something blocks it.

Everything else stays in **Unsequenced plans**: small features, tooling,
independent tracks. They are real plans and still run via
`/execute <name>`; they simply have no position. Do not invent an order
for them to make the table look complete.

Three tiers, and things move up as they earn it:

| Tier | Where | Means |
|---|---|---|
| Idea | `ideas.md` | Worth doing eventually, not designed |
| Plan | `plans/*.md` | Designed and executable, order undefined |
| Phase | the queue table | A plan whose order matters |

---

## Step 4 — File structure

Required sections, in this order. `## Queue` is the machine-readable contract
`/execute` parses — keep its shape exactly.

```markdown
# <Project> — Roadmap

<One paragraph: what this file is for.>

## Where we are

<Built and proven / known broken / missing. Honest.>

## Ordering principle

<Why this order. One sentence per dependency that matters.>

## Queue

| # | Phase | Plan | Status |
|---|---|---|---|
| 1 | <short name> | [plans/<file>.md](plans/<file>.md) | done |
| 2 | <short name> | [plans/<file>.md](plans/<file>.md) | next |
| 3 | <short name> | [plans/<file>.md](plans/<file>.md) | pending |

Status is one of: `done`, `in progress`, `next`, `pending`, `blocked`.
A `blocked` row must say what it is blocked on.

## Unsequenced plans

Plans whose order does not matter. Run with `/execute <name>`.

- [plans/<file>.md](plans/<file>.md) — one line on what it is

## Phases

<A section per queue row: goal, why it is placed there, and anything the plan
file itself does not cover. Do NOT restate the plan — link to it.>

## Backlog — no plan yet

<Real work nobody has planned. This is the section that keeps a roadmap
honest; without it the project looks finished when it is not.>
```

Then add the usual per-project doc sections the project's own conventions
require (a `## Code and asset files` note and `## Optimizations and Features`
where that is the house style).

---

## Step 5 — Wire it up

- Add `ROADMAP.md` to `CLAUDE.md`'s **File Layout** and **Documentation
  Files** sections if it is not there.
- Plan files that belong to a phase may carry a one-line pointer
  (`> Part of the roadmap — see ROADMAP.md for order`). They must **not**
  carry a phase number: the queue table is the only place order is written,
  and a number in the plan file is a second copy that will drift.

---

## Step 6 — Report

Tell the user: phases in the queue and their statuses, what changed in this
sync, unsequenced plans, and any drift found. Do not commit unless asked —
`/execute` commits roadmap updates itself at a phase boundary.
