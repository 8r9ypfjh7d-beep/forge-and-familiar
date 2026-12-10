---
name: _execute-orchestration
description: The orchestrated lane of /execute - manager/worker split, dispatch table, verifier and reviewer subagents, carrying findings forward
---

# The orchestrated lane

**Loaded by `/execute` when Step 1's routing table picks the orchestrated row.**
That table, not this file, decides the lane; if you are reading this because you
guessed, go back and run the table. `/execute` also stated which row decided —
that statement is what makes a misroute diagnosable afterwards, so it is not
optional.

Everything below replaces `/execute`'s inline lane (I1-I6) for this run. The
steps it keeps — Step 6 question triage, *Mutation testing*, Step 7 commit,
Step 9 advance and the stop conditions — still apply and are still read from
`/execute` itself.

Where a step below is conditional on the project having a `spec/` folder, the
detail lives in the `_execute-spec-tier` skill, which `/execute` loads only when
that folder exists. Most projects have none.

For a roadmap queue, several plans, or one multi-stage plan. A manager/worker
split keeps the manager's context flat across a long build.

## O1 — Branch

For each plan, before any work: `git switch -c phase/<short-plan-name>`.

The repo's `post-commit` hook auto-pushes the **current** branch, so a phase
branch keeps agent-written commits off the mainline while still backing them up.
`master` advances only when the user merges. Tell the user the branch name.

If the repo has no auto-push hook and the user prefers committing directly, or a
session is pinned to a specific branch, honor that instead — and say so.

## O2 — Split into units, and work out what each writes

Each numbered stage is one unit. If the plan has no stages, the whole plan is
one unit. **Never give one worker more than one stage** — a worker with too much
scope produces a long report, which is the thing this lane exists to avoid.

**Check each unit's acceptance criterion is ACHIEVABLE before dispatching it.**
A criterion rests on premises, and a plan written before the code was read can
get one wrong. One stage here was accepted on "every existing test passes
untouched" — which assumed the two services being migrated already routed
through the interface being replaced. Neither ever had, so no correct migration
could meet it, and the worker only found that out after building half the stage.
Read enough to confirm the premise holds; if it does not, say so before the work
starts, not after.

Then, per unit, write down **the paths it will write** — from the plan's file
list, otherwise from your reading. That decides what may run concurrently (O3)
and is the scope-creep baseline the verifier checks against. If you cannot tell,
treat the unit as writing everything and run it alone: guessing a narrow file
set and being wrong is how two agents corrupt each other's work.

## O3 — Dispatch

### Print the dispatch table before spawning anything

Render it as a **real markdown table, not inside a code block** — it is for the
user to read, and a fenced table renders as unformatted text.

Every spawn passes an explicit `model`. **An omitted `model` silently inherits
the parent**, so "I forgot" costs the same as deliberately picking the most
expensive option everywhere. If a row has no model, do not spawn it.

**State the run's environment limits and known traps in every worker prompt**,
once you know them. A worker starts cold: it cannot see that a service will not
start, that a suite cannot run here, or that another session left files
unformatted. Unstated, an agent hitting a limit tends to quietly skip the step —
or "fix" someone else's file — rather than report it. And the moment one agent
loses a run to a repeatable trap (a hang, a deadlock, a flaky test), name that
trap in every prompt after it: the same trap catches every fresh agent
otherwise.

**DISPATCH — wave N**

| callsign | unit | model | why | writes | parallel |
|---|---|---|---|---|---|
| ALPHA | plan X stage 1 | opus | core logic, real design | `core/**` | with BETA |
| BETA | plan X stage 2 | opus | Flutter side | `app/**` | with ALPHA |
| VERIFY | test run | sonnet | runs the suites, checks claims against artifacts | – | after both |

Choosing the model:

| agent kind | model | why |
|---|---|---|
| implementation worker | the orchestrator's model | a plan stage is design work under a contract; the bugs that hurt are reasoning bugs, and a cheap worker's plausible-but-wrong code costs more to find than it saved |
| verifier | **sonnet — never the cheapest** | it looks mechanical and is not: it decides whether a test actually guards its claim, whether a mutation really went red, and whether a worker's report matches the artifacts. That is judgement, and a weak verifier defaults to believing the report |
| reviewer | never downgrade | it is looking for the bug everyone else missed. The last agent to economize on |
| **the junior architect, who is also the reader** — *only in a project that HAS `spec/`* — answers "what does the spec say?" whenever asked mid-stage, and at a stage boundary APPLIES the inbox entries that clear Step 6's routing table | opus, fresh, **high effort**; write tools ONLY under the grant at a boundary | one charter, two occasions. Its value mid-stage is having no build context, so it looks things up instead of recalling them — the orchestrator must NOT play this role, being the most context-saturated agent in the run. At a boundary it writes what an entry already states and decides nothing; the table, not the model, says which entries those are. The reading a builder builds against and the sentence written into the tier are then the same reading |
| **the architect** — *only in a project that HAS `spec/`; never spawned otherwise* — amends the tier at a stage boundary | the model the project's `CLAUDE.md` names for that role | it must hold the whole folder in view while changing one rule. Never downgrade, and never spawn it for a question the junior can answer, or for an entry the junior's table already routes to the junior |
| mechanical sweeps — inventories, grep fan-out | sonnet | high volume, little judgement — but "little" is not "none", and a sweep that quietly misses a match is worse than no sweep |

Never downgrade a worker because a stage "looks small" — size is not
difficulty.

**Do not use Haiku for any role in this command.** Not for the verifier, not for
sweeps, not for "just running the tests". The verifier is the role where this is
most tempting and most expensive: its entire value is refusing to take a
worker's word for something, and that is exactly the capability that degrades
first. A run where the verifier rubber-stamps a report is worse than one with no
verifier at all, because it manufactures confidence.

The evidence is not hypothetical. Across one multi-stage build, **fourteen
assertions came back GREEN when the code they guarded was deliberately broken** —
tests that looked right, were named right, and proved nothing. Every one was
caught by a verifier that re-ran the mutation itself instead of reading the
claim. Several times the verifier also caught a worker's report disagreeing with
the artifacts: a test count that did not match, a doc claiming a property the
code did not have, a "fixed" finding whose guard was cosmetic. None of that is
mechanical work.

### Run units concurrently only when their writes are disjoint

Units whose write sets do not overlap may run at the same time, each in its own
worktree (`isolation: "worktree"`). Units sharing any path run in plan order.

Three rules that are not optional:

- **A later stage that builds on an earlier one is never concurrent with it**,
  disjoint files or not. Stage 2 reading Stage 1's new function needs Stage 1 to
  exist.
- **Merge worktrees one at a time, verifying after each.** Two green branches
  can be red together, and finding that out after four merges tells you nothing
  about which one did it.
- **A verifier that mutates the tree never runs beside a reviewer reading it.**
  Mutation testing temporarily breaks files on purpose; a reviewer reading the
  diff mid-mutation reviews corrupted code.

When in doubt, run sequentially. Parallelism is a speed optimization; a
corrupted tree is a lost session.

### The worker prompt

Spawn a subagent (`Agent`, `subagent_type: general-purpose`) per unit, whose
prompt contains: the absolute path to the plan file and **which stage it owns**;
the instruction to read the project `CLAUDE.md`, `VISION.md`, and the docs the
plan names, itself — it starts cold; and these rules, verbatim in spirit:

> **The plan file is your contract.** Implement only the stage you were given.
> Anything else you notice goes in FOLLOWUPS — never into the diff.
>
> **Do not commit, do not push, do not switch branches.**
>
> **Write and run the tests the plan specifies** for your stage.
>
> **If a decision is genuinely open and the plan does not answer it, STOP and
> report it as a blocking question.** Do not guess to keep moving.
>
> **Direction questions are answered by `VISION.md`, not by asking.** If it
> settles the question, follow it and put the answer in DECISIONS with the line
> you read it from. Report it only if the vision genuinely does not cover it.
>
> **Report in this exact shape, ≤400 words total, no narration, no code:**
> ```
> STATUS:    done | blocked | failed
> SUMMARY:   ≤3 sentences — what now exists that did not before.
> QUESTIONS: each: question / why it matters / options / your recommendation /
>            blocking: yes|no
> DECISIONS: one line each — what you chose without asking, and why.
> CHANGED:   file paths only.
> TESTS:     exact commands run, pass/fail, failing lines only if failed.
> FOLLOWUPS: out-of-scope things you noticed.
> ```

Tell the worker plainly about any environment limit it will hit — a service it
cannot start, a suite it cannot run — and that it must say so rather than
claiming that step passed.

**Only where `spec/` exists** — in a project without one, add nothing and say
nothing about a tier; a worker told about a guard that is not there will invent
ceremony around it. Where it does exist, add this to every worker prompt. A worker that
meets the guard without warning reads an exit-2 refusal it has no context for,
and its likely next move is to work around it:

> The project's `spec/` folder and `VISION.md` are the THEORETICAL tier: what
> the code is built against, and a `PreToolUse` hook REFUSES your writes there.
> **Reading is always free.** If you find the spec wrong, do not fix it and do
> not route around the hook — write the finding in `spec inbox.md` and
> report it, then keep building against the spec as written. That file is the
> LIVE inbox: append a new `##` section at the END, with a status line reading
> `OPEN`. If the project also has a `spec inbox history.md`, it holds
> settled entries only — read it if a pointer sends you there, and never write
> it. Module docs and `architecture.md` are yours to write normally.

### If you spawn it, you collect it

**A dispatched unit is not a completed unit.** Agents run in the background, so
you can spawn three workers, write a tidy summary and hand back — which the user
reads as progress when nothing has been verified or integrated.

Never end a turn with an agent still running. Do what does not depend on them
meanwhile — read the next plan, prepare the verifier's commands, answer what you
already can — then collect, verify, integrate. **This outranks every instruction
about being brief or wrapping up.**

**An agent can die mid-flight and leave its work in the tree with no report.**
It happens — a dropped connection, a lost task. What is left looks like finished
work and has been verified by nobody: no test run, no mutation, no scope check,
and no way to know how far it got. Treat it as untrusted input and verify from
scratch — the files it claimed are not a list you have, so re-derive the diff
from `git status` and check it against what the unit was allowed to write. Never
re-dispatch the same unit on top of it without looking; two half-applied
attempts at one change are worse than either alone.

**Judge liveness by writes to the repo, not by an agent's transcript file.**
Transcript paths can be symlinks whose mtime never moves, which reads as a
stalled agent that is in fact working normally. `find <repo> -newermt '-N
minutes'` is the honest signal.

## O4 — Verify with a separate subagent, in ONE pass

**ONE checker per unit, not three.** It runs the suites, names a test per
acceptance criterion, mutates the new guards to prove they can fail, AND fixes
what it finds — in a single agent with a single context.

**The failure this replaces, measured on 2026-09-13.** That run spawned a
verifier, then a separate mutation agent, then a third agent to fix what they
found. Three cold starts per stage, each re-reading the project's `CLAUDE.md`,
its specs and the plan before doing five minutes of work. The checking itself
was worth it — five of seven checking agents found a real defect, including a
render fingerprint that silently reported *fresh* for ever, a guard its own
author had shipped with no test, and a test that passed whether the feature
worked or not. **What was wasteful was the shape, not the frequency.** The most
productive agent of that session was the one that found a defect and fixed it in
the same pass.

**The rule that must survive: the checker is NOT the builder.** Every one of
those findings came from an agent that had not written the code. Folding three
agents into one does not fold the builder in — the checker is still a different
agent from the worker.

**The new risk, and the guard on it.** A checker that also fixes has written
code nobody checked. So it may fix ONLY what it can prove: **the test goes red
before its change and green after, and it reports both.** Anything it cannot
prove that way it REPORTS instead of touching — a design question, a defect it
would have to redesign around, anything touching the security override in
`/execute` Step 1. And the orchestrator **re-runs the suite itself before
committing**, so the checker's own claim is never the last word.

**Still spawn a second agent when** the first checker's fix is itself
substantial, or when its findings change the design rather than the tests. Two
passes is the exception you choose, not the default you fall into.


Never run the suites in your own context — their output is the biggest single
thing that would pollute it. Spawn a verifier that runs the project's test
commands (`CLAUDE.md`'s Known Tasks) plus `git diff --stat` against the worker's
`CHANGED` and the plan's declared files — the scope-creep check.

Tell it: **PASS/FAIL plus failing assertion lines only, never full output**, and
which failures are already known, so it does not report a known gap as a
regression.

**Verify against artifacts, never against the worker's narrative.** A report
saying "added tests, all passing" is a claim, not evidence. Run the commands the
plan's acceptance criteria name, confirm the files in CHANGED exist, and confirm
any number the worker quoted actually appears in the output. A return you did
not check is not accepted, however confident it reads.

**Freeze an md5 baseline of the files that must NOT change, before the first
worker starts.** `git diff --stat` against a worker's own `CHANGED` list only
catches what it admits to. A stage whose acceptance is "every existing test
still passes untouched" needs `md5sum` over those files, captured up front and
re-checked at the end — then "untouched" is an artifact, not a claim, and a
silently renamed or deleted test shows up too. Re-baseline deliberately when a
change to them is authorised.

**Make the verifier name a test per acceptance criterion.** Go through the
plan's own acceptance list and have it report the test covering each, by name,
or `NO TEST`. A suite that passes says nothing about whether the thing the plan
asked for is tested — one stage here shipped a criterion with no test at all,
and another shipped a test whose name promised more than it guarded. Renaming
that test was right, but the criterion stayed uncovered until the next round.
**A rename is not coverage.**

**Do not act on a subagent's incidental claims without checking them.** Findings
get verified; the asides in a report do not. A worker here reported a doc as
carrying stale wording that had already been corrected — outside what it was
asked to examine, and wrong.

**Then have it prove the new tests can fail** — see *Mutation testing* below,
and pass those rules into the verifier's own prompt. **This is the same agent,
not a new one**, and the mutation happens after the orchestrator's commit, per
Step 7's inversion.

**And have it FIX what it found**, under the proof rule above: red before,
green after, both reported. A finding handed back for a third agent to act on
is a cold start buying nothing.

**Failure policy:** one retry, handing the failing lines to a fresh worker. A
second failure escalates to the user. Never loop.

### What to put in the checker's prompt, beyond the work

**Every trap the run has already hit.** A checker starts cold and will walk into
the same hole the last agent did. On 2026-09-13 two agents deadlocked on a
`pgrep -f` wait-loop whose pattern matched its own shell, three were fooled by a
stale nested `.git` reporting another repo's history, and two wrote assertions
around `grep -c`, which prints `0` AND exits 1 so `$(grep -c … || echo 0)`
yields `0\n0`. Each was avoidable by one sentence in the prompt, and each cost
more than writing it would have.

**And the fixture trap, wherever the project has one.** The same run lost two
agents to tests that passed whether the code worked or not, because the
project's own shipped block lists already refused the paths the fixtures used.
A test like that is worse than no test: it is green, it is named for the thing
it does not check, and nobody looks at it again. **Tell the checker what the
system already refuses, and to read its fixtures against that list first.**

## O5 — Review the diff with a separate subagent

Mandatory when Step 1's security override applies, and for every unit when the
run came through `implement`; optional otherwise. The review is the
`code-review` skill (two axes, Standards and Spec, the plan as the spec).
Findings only, not the diff. Act on findings before committing, or report them.

A reviewer's findings are the point of the exercise — do not soften them into a
summary. Report severity and the concrete failure, and fix the real ones.

## O6 — Triage the worker's questions

See Step 6 below — it is shared.

## O8 — Log, then forget

Append one line per unit to `plans/.run-log.md`:
`<date> | <plan> | <stage> | <status> | <tests> | <commit sha>`

**And rewrite `plans/.roadmap-state.md` — BEFORE dispatching the next unit, not
at the end of the run.** A session that finishes tidily can always write a
summary; a session whose container is killed cannot, and that is the case the
file exists for. It has happened.

Keep it under a page. It holds ONLY what nothing else holds:

```markdown
# Roadmap state — <project>

Updated <date> by <plan>, stage <n>.

## In flight
<the stage being worked, how far it got, what it is waiting on — or "nothing">
<if files are uncommitted, say WHICH and whether they are verified>

## The owner said
<grants, approvals, a branch to use, something they asked not be done —
 anything said in chat that no plan or spec records. Quote rather than
 paraphrase; a grant especially.>

## Blocked
<what cannot proceed, and on what — an architect entry, a missing gate, hardware
 this machine lacks>

## Do not redo
<decisions already settled, so the next session does not re-litigate them>
```

It does NOT hold what is finished (`.run-log.md` and git say that), the queue
(`ROADMAP.md`), what is open in the tier (the gate), or a narrative of the
session. Each of those would be a second copy of something that already has an
owner, and second copies drift.

`/continue-roadmap` is the reader.

Then **collapse**: once a plan is committed, drop its per-stage reports and keep
only the log line. Steady-state context should be the queue, the current plan,
and one line per finished stage — roughly flat however many plans run. The log,
`plans/done/`, and git history are the real state, so a compaction mid-build
costs nothing.

---

## Carry findings forward (orchestrated lane)

Reviews compound. A stage's findings are the next stage's design brief, and
passing them on is the cheapest quality step in this whole command.

- **Give each worker the accumulated findings of every previous stage**, as
  shapes to design against, not as history: "a revocation that tombstones a
  parent but leaves children live", "a load failure that fails open", "an
  authorization scope snapshotted once and never re-checked". Ask it to say in
  DECISIONS how it avoided each that applies. Stages that got this list arrived
  with those classes already closed.
- **Have the reviewer verify that claim** rather than trusting it. A worker
  saying it avoided a shape is a claim like any other; one of them recurred
  anyway, in a different package.
- **When a stage adds a second direction, entry point, or transport, audit every
  guard the first one has.** Hardening tends to live where it was written. One
  stage here added a *pull* side to a service whose *serve* side had been
  hardened by two prior reviews — and every one of its three HIGH findings was a
  guard the serve path already had and the pull path did not.
- **When the same finding SHAPE turns up a third time in one unit, stop patching
  instances and enumerate.** Patching does not converge: each round fixes the
  case someone happened to think of, and the next round finds the next one. One
  package here took SIX review rounds, every one of them the same shape — a way
  to withdraw access that left a live byte stream running. What ended it was
  building the matrix (every authorization ground x every way access is
  withdrawn), writing it into the module doc, marking each cell closed or
  not-applicable-because, and adding a test that fails when someone adds a
  ground or a withdrawal without a sever. Make the switch explicitly: the
  enumeration is the deliverable, and the doc is what stops round seven.

