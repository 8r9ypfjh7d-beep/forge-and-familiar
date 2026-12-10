---
description: Execute a plan, several plans, or the roadmap queue — routing to inline or orchestrated execution by a mechanical rule, not a judgement call.
---

Execute planned work end-to-end. This command replaces `/execute-plan` and
`/execute-plans`: it decides **how** to run the work rather than making the user
pick the right verb.

---

## Step 0 — Establish the queue

In priority order:

- **Plan names given as arguments** — run exactly those, in the order given,
  whether or not they are on the roadmap.
- **The word `roadmap`, or no argument in a project that has a `ROADMAP.md`** —
  take the `## Queue` table's rows in order, skipping any marked `done`. Run
  ONLY those. Plans sitting in `plans/` that the table does not list are
  unsequenced on purpose (small features, tooling, independent tracks); say
  they exist and were not included, and leave them alone unless named.
- **No argument, no roadmap** — use the plan most recently discussed in this
  session. If that is not clear from context, list what is in `plans/` and ask
  which to run. Never offer to run the folder: `plans/` has no inherent order
  and may hold speculative plans.

Present the queue and get one approval for the whole run.

---

## Step 1 — Route: inline or orchestrated

**Apply this rule mechanically. Do not score "how complex it feels".** A model
judging its own workload picks wrong exactly when the stakes are highest, and
nobody can tell afterwards which branch it took or why.

| Condition (first match wins) | Lane |
|---|---|
| `--solo` in the arguments | **inline** |
| `--orchestrate` in the arguments, or invoked as `/execute-orchestration` | **orchestrated** |
| The queue came from `ROADMAP.md` | **orchestrated**, always |
| The queue holds more than one plan | **orchestrated** |
| The plan has 2+ numbered stages | **orchestrated** |
| Otherwise (one plan, no numbered stages) | **inline** |

State which lane you took and which row of the table decided it, in one line,
before doing anything else. If a run is misrouted, that line is what makes it
diagnosable.

`/execute-orchestration` is this command with that row already chosen — reach
for it when the table would say inline and a checker who is not the author is
worth the extra cold-start cost anyway.

**One override that is not the user's to skip:** whichever lane you are in, a
plan or stage touching **authentication, authorization, grants, crypto, or a
network transport** gets a separate reviewer subagent — I5 below in the inline
lane, O5 in the `_execute-orchestration` skill — and a pause for approval before
its commit. Autonomy settings do not waive this.

---

## Step 2 — Read context before touching anything

Both lanes. Re-read the global `.claude/CLAUDE.md` and the project
`CLAUDE.md`. Then read only the documentation files the project `CLAUDE.md`
lists as relevant — not the raw code files. Read each plan you are about to run,
in full.

**Look for the plan's own stop point.** A plan may say, in its Next Steps or a
stage note, to stop after a particular stage for review. That instruction
outranks the queue: run to it and stop, saying why. A plan that names a
checkpoint usually names it because everything after rests on that piece.

**Does this project have a `spec/` folder?** One `ls` answers it, and the answer
changes several steps below. **Most projects do not have one, and most should
not** — the pattern earns its place only where a design decision is expensive to
re-derive and easy to reverse by accident. **If there is no `spec/`, this run has
no theoretical tier, no inbox, no junior and no architect** — ignore every
paragraph marked *"only where `spec/` exists"*, spawn neither of those two
agents, and run exactly as this command did before the tier existed. Nothing is
lost by their absence; they are machinery for a problem the project does not
have.

Where it does exist, it is the **theoretical tier**: what the code is built
against, guarded by a `PreToolUse` hook, and writable only under a grant. The
line that decides what is in it: *when a document and the code disagree, which
one is wrong?* If the code — theoretical. If the document — practical, and any
agent may fix it. Read `spec/spec.md` (or the folder's index) before the run and
treat it as binding on every stage.

Read `VISION.md` (project root) and keep it in context for the whole run. It is
the answer key for direction-level questions — purpose, users, ordered
priorities, non-goals, tradeoff defaults, hard constraints — and Step 6 answers
from it instead of interrupting the user.

**If there is no `VISION.md`, stop before implementing anything and say so.**
Tell the user this run has no direction-level answer key, so any question the
plans do not settle will come back to them mid-build, and offer to write one now
with `/vision` (a few minutes, once per project). Wait for their reply. If they
say run without it, run — and forward deep questions as they come.

---

## Step 3 — Preflight (orchestrated lane, and any run that will commit)

1. **Working tree must be clean.** `git status --short` — if anything is
   uncommitted, STOP and ask what to do with it. Commits here are whole-tree
   per the global rules, so uncommitted work would be swept into a commit
   describing something else.
2. **Ask how autonomous to be**, unless already said: pause for approval
   between plans (default), or run the queue unattended. The security pause in
   Step 1 applies either way.

---

# Inline lane

For one plan with no numbered stages. You do the work yourself; no subagents
except where noted.

## I1 — Implement

Apply all changes the plan describes, and update the documentation files your
changes make stale, plus the project `CLAUDE.md`.

If the plan has a non-empty `## Architecture Diagram Changes` section, replace
the `## Component diagram` Mermaid block in `architecture.md` with it.

## I2 — Tests

Write tests alongside the changes, then run them:

1. The project `CLAUDE.md`'s Known Tasks for how to run them.
2. Failing that, the plan's `## Tests` section.
3. Skip gracefully if neither defines any.

**Then prove the tests can fail** — see *Mutation testing* below. It applies
to you here exactly as it applies to a verifier subagent, the commit-first rule
included.

## I4 — Verify with a separate subagent, ALWAYS

One fresh agent (sonnet), before you commit. Not only for security work — that
is I5, and it is a different job.

**The author is the worst reader of their own diff.** Everything the
orchestrated lane catches, it catches because the checker is not the builder;
inline work has been checked by the agent that wrote it, which confirms
nothing. On 2026-09-07 an inline pass put three wrong facts into a diagram —
a component edge wrong at both ends, a count that a verb added an hour earlier
had already changed, and a stale method list contradicting a correction two
sections below. All three were re-read by their author and passed. A doc audit
found them the same day.

Give it the plan and the diff, and ask for four things:

- **the tests, re-run by it** — not your report of them;
- **a test named per acceptance criterion, or `NO TEST`**. A green suite says
  nothing about whether the thing the plan asked for is covered, and a renamed
  test is not coverage;
- **`git diff --stat` against the plan's declared files** — the scope check;
- **anything the diff asserts that the code does not do.** A comment, a doc
  line or a test name claiming a property is a claim like any other.

Findings only, never the diff back. One retry on a failure, then stop and say
so rather than looping.

**Skip it only for a change with no behaviour and no claim** — a typo, a
formatting pass, a link fix. If you are unsure whether the change has a claim
in it, it does.

## I5 — Review (when Step 1's security override applies)

Spawn a reviewer subagent with the plan and the diff; ask for **findings only,
not the diff**. Act on findings before committing, or report them. The review
is the `code-review` skill (two axes, Standards and Spec, the plan as the spec);
run under `implement`, this step is mandatory whether or not the override
applies.

## I6 — Finish

Run `update-doc`, move the plan to `plans/done/`, and commit — see Step 7.

---

# Orchestrated lane

For a roadmap queue, several plans, or one multi-stage plan. A manager/worker
split keeps the manager's context flat across a long build.

**Load the `_execute-orchestration` skill now** — it carries this lane in full:
O1 branch, O2 split into units, O3 dispatch (the dispatch table, the model
choices per role, concurrency, the worker prompt, collecting what you spawn),
O4 verify, O5 review, O6 triage, O8 log, and *Carry findings forward*.

Load it because Step 1's table picked this row, and say which row that was. Do
not reconstruct the lane from memory: the dispatch table and the worker prompt
carry rules written after specific failures, and a remembered version quietly
drops them.

The steps below — *Mutation testing*, Step 6, Step 7, Step 9 and the stop
conditions — apply to BOTH lanes and stay here.

---

## Mutation testing (both lanes)

For each protection the work added, break it deliberately — revert the guard,
flip the comparison, delete the clause — confirm the matching test goes red,
restore, and confirm green. A test that passes with the code it guards removed
is not a test. Report the mutation made for each.

**There is a script for this, and it enforces what the rules below only ask
for:** `commands/mutate.sh --file <path> --sed <expr> --test <regex> --pkg <dir>`
(from `projects/claude code/`, same as `commit-sweep-scan.sh`). It backs up by
`cp`, refuses to run when the test is ALREADY red, aborts when the sed matched
nothing — the two ways a hand-run mutation silently proves nothing — runs the
mutation at `-count=5`, restores, and exits non-zero unless the md5 pair
matches. It never invokes git. `--cmd 'pytest -k {TEST} {PKG}'` retargets it at
another language. Prefer it over doing this by hand; do it by hand only when the
mutation is not a single sed, and then follow every rule below.

**This damages the tree on purpose, so it runs under a protocol, not on trust.**
Anyone told to break code and "restore" it will eventually restore the wrong
thing and report success. That cost one session an hour of uncommitted work: a
verifier read "restore" as "match the commit", ran git against an uncommitted
tree, reverted an implementation plus five security fixes, deleted a test file
it judged broken, and reported `TREE RESTORED: yes`.

- **Commit first, then mutate.** The one rule that makes the whole class of
  accident survivable — with the work committed, a botched restore is
  `git checkout` away from correct instead of unrecoverable. It inverts
  verify-then-commit, and the inversion is the point. Commit once the suite is
  green; mutate after.
- **Forbid, by name: `git checkout`, `git restore`, `git stash`, `git reset`,
  and deleting any file.** Restoring means `cp` from a backup made beforehand.
- **Require proof, not a claim.** `md5sum` each file before mutating and after
  restoring, and report the pair. A `git diff --stat` that "matches" proves
  nothing if the baseline was captured wrong.
- **Run each mutation at `-count=5` or more, and report red/total.** A single
  run cannot tell a real guard from one that fires on a coin flip. Two tests in
  one build caught their mutation only about HALF the time — map iteration order
  decided it — and at `-count=1` both looked sound. **Anything short of N/N red
  is a test that does not guard its claim**: rewrite it and say so.
- **md5 proves the RESTORE, not the mutation.** The pair says the tree came
  back; it says nothing about whether the test ever went red. In one build a
  worker reported `RED 5/10` for a mutation later measured at `0/10` — the test
  never guarded that code at all. So the verifier must **redo the two or three
  most important mutations itself**, and a red/total nobody re-observed is not
  evidence.
- **A file that fails to compile is a blocking report, never a deletion.** The
  file deleted above held the helpers the other tests imported — removing it is
  what broke the build it was blamed for.
- **Name the expected failures up front** — known flakes, another session's
  unformatted files — so they are not "fixed".
- **A "followup" that is the same defect somewhere else is an incomplete fix.**
  One worker closed a revocation hole on one authorization ground and filed the
  other two grounds under FOLLOWUPS. That reads as done and is not — the
  property the code documented was still false. If a followup is the same
  finding in another place, it belongs in the diff or in a blocking report,
  never in the trailing list.

---

## Step 6 — Question triage (both lanes)

Answer it **yourself** when the answer already exists:

- in the plan (its Decisions or Approach), or
- in `VISION.md` — its `Priorities` list is ordered, so when two conflict the
  lower number wins, or
- in `CLAUDE.md` / `ROADMAP.md` / a module doc, or
- as a settled project convention, or
- it is a pure implementation choice with no user-visible or security effect.

Say which part you derived it from, record it, and keep going.

**Do not hand the user a question that is too deep for mid-build.** A question
is too deep when answering it means re-deciding what the project is *for* rather
than how this stage is built — "should this support multiple users?", "speed or
simplicity here?", "how far should this generalize?". Those are exactly what
`VISION.md` exists to answer. Asking them mid-build is how a build stalls on a
conversation that should have happened once, before the queue started.

Forward a deep question only when the vision genuinely does not cover it **and**
the work cannot proceed either way. Then ask it as a vision question: give your
reading, ask the user to confirm or correct, and offer to fold the answer into
`VISION.md` so it is settled for every later run.

**NO `spec/` FOLDER? THEN THERE IS NO ARCHITECT, AND YOU NEVER SPAWN ONE.**
Most projects have no `spec/`, and in those none of this applies: there is no
tier, no inbox, no reader, no junior, no architect and no grant. An
"architectural" question is just a question, answered by the ordinary rules
above — from the plan, from `VISION.md`, from a module doc, or forwarded to the
user. Do not invent an inbox, do not create `spec inbox.md`, and do not
spawn an architect session to decide a design question. Skip to
**Always forward**.

**Check with one `ls`**, and let the answer decide:

```
ls <project>/spec/ 2>/dev/null
```

**Nothing? Skip to "Always forward".** Do not load the skill below, and do not
carry its vocabulary into a project that has no tier.

**A folder? Load the `_execute-spec-tier` skill now.** It carries the fourth kind
of question and its whole route: the inbox, the junior architect and the
first-match routing table that says which entries it may apply, the architect of
record, the grant, and the rule that the build continues against the spec AS
WRITTEN rather than against its own proposal.

**Always forward** when it is a security, privacy, or authorization decision; a
change to product behavior, a wire format, or stored-data shape; a cost/scope
tradeoff; one of the plan's own Open Questions; or the worker's recommendation
was low-confidence.

Batch non-blocking questions for a natural pause. A blocking question stops that
plan — say so plainly rather than proceeding on a guess.

---

## Step 7 — Commit (both lanes)

Only after tests pass, and after the reviewer when Step 1's override applied.

One exception: the **pre-mutation commit** goes in once the suite is green,
before *Mutation testing* runs. If that round then finds a test that cannot
fail, fix it and commit again — a cheap second commit beats an unrecoverable
working tree.

**In the orchestrated lane this means O4 splits in two, and the split is not
optional.** The step order otherwise reads verify-then-commit, which puts every
mutation on an uncommitted tree and quietly loses the one rule that makes a
botched restore survivable. Run it as: suites and the scope check -> **commit**
-> the mutation pass -> a second commit if a guard had to be rewritten. A whole
build can pass through this section mutating uncommitted work because the rule
lives in one place and the step order says the opposite in another; when they
disagree, the step order is what actually happens.

- **After each verified stage** (orchestrated): one whole-tree commit, one
  imperative line, ≤50 chars, no body, no trailers.
- **At the plan boundary:** run `update-doc`, move the plan file to
  `plans/done/`, run `roadmap` to sync `ROADMAP.md` (marking the queue row
  `done` and the next one `next`), and make the closing commit. That commit is
  what makes "which phases are done" answerable from git history alone.
- **A plan carrying a `Status: DEFECTS OPEN` line** is one whose stages are
  code the project already owes rather than features. Update that line as
  stages close — `DEFECTS OPEN - <n> stages` while any remain, `DEFECTS CLOSED`
  when the last one lands — because the project's gate reads it, and a stale
  line either hides work that is still owed or keeps reporting work that is
  done. Leave a stage OPEN if it is blocked on an inbox entry, and say which:
  a blocked stage is not a finished one, and building it anyway means choosing
  the reading the architect was asked to settle.
- **Inline lane:** one commit at the end, same rules.

Never commit a stage that is still awaiting its mandatory review. If a hook or
a standing rule pushes for a commit before that gate, say why you are holding
and what you are waiting on.

---

## Step 9 — Advance

Pause for the user's OK if that is the chosen autonomy level, then move to the
next plan and return to Step 1 (a later plan may route differently).

When the queue is empty, report: plans completed, lane taken for each, branches
created, tests run, questions still open, and every FOLLOWUP collected — those
are next session's candidate plans.

---

## Stop conditions

Stop and ask, rather than pressing on, when:

- a worker reports `blocked`,
- the same unit fails verification twice,
- the working tree has changes you did not expect (someone else is working),
- a plan's Open Questions include one the user must answer before its first
  stage can start,
- a reviewer finds a security issue.
