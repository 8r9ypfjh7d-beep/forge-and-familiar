---
description: Resume a project's roadmap in a fresh session - read the state file, report where the work actually stands, then continue
---

Pick up a project's roadmap where the last session left it.

Use at the start of a session that is continuing work somebody else (or a dead
container) was in the middle of. **This command orients first and works second**
— the failure it exists to prevent is a fresh agent reading a green gate,
concluding all is well, and rebuilding something that was half-done or
re-deciding something already settled.

---

## Step 1 — Read the four things that hold state, in this order

Each answers a different question, and none of them answers another's. Read all
four before saying anything.

| File | Answers |
|---|---|
| `plans/.roadmap-state.md` | **what is IN FLIGHT**, and what the owner said |
| `ROADMAP.md`'s `## Queue` | which phase is next, and what is done |
| `plans/.run-log.md` | one line per finished stage — the record |
| the project's gate (`verify.sh` or equivalent) | what is open RIGHT NOW: unanswered architect questions, unfixed defects, a dirty tree |

**If `plans/.roadmap-state.md` does not exist**, say so and carry on from the
other three — it is written by `/execute` at stage boundaries, so a project that
has not run one since the convention arrived simply has none. Do not invent its
contents from the git log.

Also run `git status` and `git log --oneline -5`, and check which branch you are
on. A dirty tree with no explanation in the state file is the single most
important thing to surface: it is work of unknown provenance, verified by
nobody.

---

## Step 2 — Report before doing anything

Tell the user, in this order and briefly:

1. **Where the roadmap is** — the phase, and what the queue says is next.
2. **What is in flight**, from the state file: the stage, how far it got, and
   what it was waiting on.
3. **What the gate says is open** — an unanswered architect question blocks the
   stage that depends on it; say which.
4. **Anything the owner said** that the state file recorded — a grant, a
   branching instruction, an approval, a thing they asked not be done.
5. **Anything you cannot account for**: uncommitted files the state file does
   not explain, a branch that is not the one the state file names, a stage
   marked in-flight whose files are untouched.

Then ask whether to continue, unless the state file records a standing
instruction to run unattended.

**Do not start work in the same turn as the report.** A wrong reading is cheap
to correct before the first edit and expensive after.

---

## Step 3 — Continue

Hand off to `/execute`, which owns the routing and the lanes:

- The state file names a stage IN FLIGHT → `/execute <that plan>`. Say what the
  previous session had already done so the work is not repeated. If its files
  are uncommitted and unverified, the first job is to establish whether they are
  sound, not to build on them.
- Nothing in flight → `/execute roadmap` for the queue, or `/execute <plan>` if
  the user names one.
- The gate reports an open architect question that blocks the next stage →
  `/architect` first. Building against an unanswered entry means a builder picks
  the reading the inbox exists to prevent.

---

## Step 4 — Keep the state file honest as you go

`/execute` writes it at stage boundaries. If you are working outside `/execute`
— answering questions, fixing a defect by hand — and the situation changes in a
way the next session would need, update it yourself.

**The rule that makes the file worth having: write it AS THE WORK HAPPENS, never
at the end.** A session that is about to end tidily can write a summary; a
session whose container is killed cannot. The second case is the one this file
exists for, and it is not rare — it happened on the run this convention was
written during.

Keep it SHORT. It holds what nothing else holds:

- the stage in flight and how far it got
- what the owner said that is not in a plan file — a grant, an approval, a
  branch to use, something they asked not be done
- what is blocked, and on what
- what the next session must not redo

It does NOT hold: what is finished (`.run-log.md` and git), what the queue is
(`ROADMAP.md`), what is open in the tier (the gate), or a narrative of the
session. Every one of those is a copy that will drift from its original.
