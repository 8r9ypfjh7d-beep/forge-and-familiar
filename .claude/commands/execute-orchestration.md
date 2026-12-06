---
description: Run /execute with the lane forced to orchestrated — manager/worker split, verifier and reviewer subagents — skipping the routing table rather than consulting it.
---

Execute planned work end-to-end **in the orchestrated lane**, whatever
`/execute`'s routing table would have picked.

This is `/execute --orchestrate` with a name. It exists as its own command for
two reasons: a lane you have to remember a flag for is a lane nobody uses, and
**invoking this IS the user asking for subagents** — which matters in a session
that otherwise may not spawn them.

---

## What this changes, and it is exactly one thing

Run **`/execute` in full**. Load it now and follow it, with a single
substitution:

> **Step 1 — Route.** Do not run the routing table. The lane is
> **orchestrated**, because the user named it. State that in one line —
> *"lane: orchestrated, forced by `/execute-orchestration`"* — and move on.

Everything else is `/execute`'s and is not restated here: Step 0's queue and its
one approval, Step 2's context reading and the `spec/` question, Step 3's
preflight, Step 6's question triage, *Mutation testing*, Step 7's commit rules
including the commit-before-mutate inversion, Step 9, and the stop conditions.

**Do not reconstruct any of it from memory.** A wrapper that restates the parent
command is a second copy that drifts, and the rules most worth having are the
ones written after a specific failure.

Then **load the `_execute-orchestration` skill**, which carries the lane itself:
O1 branch, O2 split into units, O3 dispatch (the dispatch table, the model per
role, concurrency, the worker prompt), O4 verify, O5 review, O6 triage, O8 log,
and *Carry findings forward*.

---

## When to reach for this over `/execute`

The table already forces this lane for a roadmap queue, for several plans, and
for a multi-stage plan — so for those, `/execute` and this command do the same
thing and either is fine.

Reach for this when the table would have said **inline** and you want a checker
who is not the author anyway:

- one plan, no numbered stages, but it touches something expensive to get wrong;
- work you will not read closely yourself before it ships;
- a long single-stage build where a flat manager context is worth the overhead;
- anything where "the agent that wrote it also checked it" is not good enough.

**Forcing costs real time and tokens.** Every unit is a fresh agent that starts
cold and re-derives context the parent already has. For a genuine one-file
change that is waste, and `/execute` picking inline was right; the judgement
this command asks of you is whether a second reader is worth that.

---

## What forcing does NOT waive

- **The security override.** Authentication, authorization, grants, crypto or a
  network transport still gets the O5 reviewer and still pauses for approval
  before its commit. Naming the lane yourself is not consent to skip that.
- **The preflight.** A dirty working tree still stops the run and still asks.
- **`VISION.md` missing** still stops the run before implementing, per Step 2.
- **The stop conditions.** A blocked worker, a unit that fails verification
  twice, unexpected changes in the tree, a plan's unanswered Open Question, a
  reviewer's security finding — all still stop and ask.
- **The `spec/` tier.** If the project has one, `_execute-spec-tier` still rules
  the inbox, the junior, the architect and the grant. A worker never edits
  `spec/`, and a forced lane does not change who may.

If you find yourself reasoning that the forced lane makes one of these
unnecessary, that is the reasoning the list exists to stop.

---

## Arguments

The same as `/execute`: plan names to run in order, the word `roadmap`, or
nothing. `--orchestrate` is redundant here and harmless. **`--solo` is refused**
— it contradicts the command's only job; say so and ask which of the two the
user meant rather than silently picking one.
