---
description: Audit the project's docs for token cost vs. value, then cut, condense, or fix what does not earn its place.
---

Audit documentation token cost vs. value across the project. The purpose of docs is to replace reading code — an agent reads docs instead of code files when working with a module's API. Use this as the lens for ALL judgements throughout this task.

---

## Step 0 — Read project context

1. Delete `_concise_doc_findings.md` and `_reviewer_changes.md` if they exist from a previous run.
2. Read projects `CLAUDE.md`.
3. Extract any files listed under "Non-Documentation Files" (or equivalent section). These are owner notes, planning docs, vision files, ideas lists, etc. **Never treat them as candidates for any change — skip them entirely in all steps below.**
4. **Does this project have a PROTECTED tier?** One `ls <project>/spec/`. **No `spec/` folder means no tier at all** — nothing here applies, every doc is a normal candidate, and a `VISION.md` (if the project even has one) is audited like any other file. Most projects are this case. Where `spec/` DOES sit beside the project's `CLAUDE.md`, that folder and `VISION.md` are OUT OF SCOPE — exclude them from the inventory, classify nothing in them, propose no cuts; read that `CLAUDE.md` for which documents it calls theoretical, since the membership is the project's to declare. Why: the tier is what the code is built against, so Step 2's test — *would a reader be missing something needed to do the task?* — is the wrong lens. A tier passage nothing has built yet is a REQUIREMENT, and that test scores it CUT. Tier bloat is real but it is the architect's to cut: append an `OPEN` entry to `spec inbox.md` saying what looks redundant.
5. Note any `ideas.md` or `unimplemented.md` files — you may need to move content there later.
6. For each doc, read its CLAUDE.md Documentation Files entry to understand its declared purpose and any existing required-read dependencies. Use this as the lens for all classification decisions — a section essential to the doc's purpose is KEEP even if it duplicates content in a companion.

---

## Step 1 — Size inventory

Run:
```
"<prog-root>/projects/claude code/commands/consice-doc-scan.sh" <project-root>
```
It prints what it SKIPPED and why, then the docs to audit largest first, then
the code total for scale. **Show the user its output** — the inventory is the
one moment they see the whole picture before approving cuts, and a summary of
it is not the same thing.

**Read the skipped list.** The filtering is the point — what you never see you
cannot audit by mistake — but a hidden file you should have audited is the
failure mode. If one belongs in the audit, re-run with `--include <path>`;
never reach around the list.

---

## Step 2 — Classify content and save findings

**More than eight docs in Step 1's inventory? Load the
`_consice-doc-orchestration` skill now** and run this step from it. It batches
the docs by directory across worker subagents, and carries the one rule that
makes the fan-out safe: a worker holding one file cannot decide CUT, because CUT
means "covered somewhere else" and it cannot see somewhere else. Workers flag;
the manager arbitrates. Say that you loaded it and how many batches you made.

Eight or fewer, read them inline — the fan-out costs more to set up than it
saves, and a manager that has read every doc itself makes better cross-file
calls than one reading summaries.

The rubric below is the same either way, and the skill hands it to each worker.

For each doc file that is a token-cost candidate, read it and classify each section:

- **KEEP** — behavioral rules, runtime details, non-obvious mechanics, gotchas, examples that demonstrate a pattern an agent needs to do a task without reading code
- **UNIMPLEMENTED** — describes behavior or features not present in the current codebase. **Before using this class, ask which one is WRONG** — it has three causes and they end in three different places. See *"Unimplemented" has three causes* below; guessing turns a defect into a wish.
- **CODE-DEFECT** — the doc records an OBLIGATION the code fails to meet: a rule from a protected `spec/` tier, an acceptance criterion, a documented guarantee, a stated invariant. The doc is RIGHT and the code is wrong. Never cut, never move to `ideas.md`, never "correct" the doc to match what was built — that erases the only record that the code is in breach. Step 5 routes these into a plan.
- **CUT** — redundant: already conveyed in this file, OR is a full explanation that belongs more appropriately in another file and cutting it won't block any task. Keeping cross-file duplication is only justified for (a) brief reminders/pointers or (b) cases where the source doc is disproportionately large to navigate for one piece of info.
- **FIX** — stale or incorrect content (wrong imports, broken links). Also treat Known Tasks prose paths (backtick-quoted filenames, directory references) as FIX candidates — verify each one matches current file locations.
- **CONDENSE** — applies only within a `## Optimizations and Features` section: two or more entries that are genuinely duplicate or near-identical, or clearly mergeable into one entry without losing distinct information. Never applies to a single, genuinely distinct, non-obvious entry — those are exempt from CUT and CONDENSE alike.

The test for CUT: *if this section were removed, would a reader — who has already read all required companion docs for this task — be missing something they need to complete the task without reading code? If yes: KEEP. If no: CUT.*

### "Unimplemented" has three causes, and only one of them is an idea

A doc saying the code does something it does not do is a **disagreement**, and this
command's whole job is deciding what to remove — so it is the command most likely
to resolve that disagreement by deleting the evidence. Ask the sorting question
from `protect-spec`: **when this document and the code disagree, which one is
wrong?**

| Cause | Where it goes |
|---|---|
| Nobody ever promised it — a sketch, an aspiration, a "we could" | `ideas.md` — UNIMPLEMENTED, Step 5's original path |
| The code moved and a module doc did not follow | FIX the doc — that is what module docs are for |
| **The doc records an obligation the code owes** | **CODE-DEFECT** — a plan, never a deletion |

The third is the one that costs something. Two real cases from the run this rule
was written after: a module doc said passwords were NFC-normalised before
measuring, and the code did not normalise at all — a live spec violation; and a
deploy doc said uploaded binaries were "re-hashed on the VPS and compared", while
the check compared **zero** binaries and reported success. Under the old Step 5
both would have been proposed as moves to `ideas.md`, and the second was later
graded CRITICAL by a security review.

**A doc is not automatically the wrong one just because the code disagrees with
it.** Where a project has a protected `spec/` tier the authority runs the other
way by construction, and even without one, an acceptance criterion or a stated
guarantee outranks what happens to be built.

**`## Optimizations and Features` guard**: entries in this section are exempt from plain CUT — a distinct, non-obvious entry is never removed outright, even if it looks rarely-referenced or narrow, since guarding against silent removal is the section's purpose. Only classify an entry CONDENSE when it duplicates or is a near-identical restatement of another entry in the same section; then merge/summarize rather than delete either.

Check each doc's opening section and CLAUDE.md entry for declared required-read dependencies. Content fully covered in a required dependency is a CUT candidate — the reader will already have that information.

If two docs share heavy duplication and every task that requires one already requires the other, consider proposing a dependency relationship between them (present in Step 6). Do not propose unless both conditions hold — partial task overlap is not sufficient.

Write your complete findings to a temporary file `_concise_doc_findings.md` in the project root. Format:

```
## <filename>

### <section name>
Classification: KEEP | CUT | UNIMPLEMENTED | CODE-DEFECT | FIX | CONDENSE
Reason: <one sentence — must name what makes it redundant, not just "self-evident">
Already covered by: <section name, if CUT>
Merge target: <the other entry it's merged with, if CONDENSE>

...
```

---

## Step 3 — Check Known Tasks

For each doc with CUT candidates, check CLAUDE.md Known Tasks:
- Which tasks list this doc as a required read?
- For each CUT section: would removing it leave an agent unable to complete those tasks without reading code?
- If yes: reclassify as KEEP and note why.

Add a `Tasks check:` line to each CUT entry in `_concise_doc_findings.md`.

---

## Step 4 — Challenge your own findings (sub-agent)

Launch a sub-agent with this exact prompt, substituting `<project root>` with the actual path:

> You are an independent reviewer. The main agent has classified some documentation sections as CUT (or CONDENSE, within `## Optimizations and Features` sections). Your job is to challenge those classifications with fresh eyes — you have no commitment to them.
>
> 1. Read `<project root>/_concise_doc_findings.md` — these are the findings to review.
> 2. Read `<project root>/CLAUDE.md` — extract the Non-Documentation Files list and Known Tasks.
> 3. For each doc file that has CUT or CONDENSE entries, read that doc file in full.
> 4. For every CUT entry, apply these guards in order:
>    - **Non-doc file guard** — Is this file in the Non-Documentation Files list? If yes: reclassify entire file as SKIP.
>    - **Unimplemented guard** — Does this section describe behavior not present in the current codebase? If yes, ask WHICH ONE IS WRONG before classifying. Does the passage record an OBLIGATION — a rule from a protected `spec/` tier, an acceptance criterion, a documented guarantee, a stated invariant? Then the doc is right, the code is in breach, and it is **CODE-DEFECT**, not UNIMPLEMENTED. Only a passage nobody ever promised is UNIMPLEMENTED. Check the code yourself; do not infer breach from the doc alone, and do not infer "unimplemented" from not having found it.
>    - **Code-avoidance guard** — Is the stated reason "readable from source files"? If yes: reject that reason and reclassify as KEEP. The doc's purpose IS to avoid reading source files.
>    - **Optimizations and Features guard** — Is this entry inside a `## Optimizations and Features` section? If yes: CUT never stands — reclassify as KEEP, unless it is a genuine duplicate/near-identical restatement of another entry in the same section, in which case reclassify as CONDENSE instead.
>    - **Redundancy guard** — Is the content a full explanation that lives more appropriately in another file, AND would removing it not block any task? If yes: CUT stands. Only override to KEEP if cutting would block a task that lists this doc as required reading.
>    - **Task guard** — Would removing this section leave an agent unable to complete a Known Task that lists this doc as a required read, without reading source code? If yes: reclassify as KEEP.
> 5. For every CONDENSE entry, confirm it is genuinely a duplicate/near-identical restatement of its named merge target — not just topically related. If it adds any distinct information the merge target lacks, reclassify as KEEP instead.
> 6. Write your reclassifications to `_reviewer_changes.md` in the project root — only the entries you are changing, in the same format as `_concise_doc_findings.md`. This file is for the user to review.
> 7. Apply those reclassifications to `_concise_doc_findings.md` by REPLACING each entry's existing `Classification:` line. Do not add a second one — an entry carrying two classifications is ambiguous, and whoever reads it next silently picks one.
> 8. Return "Done."

After the sub-agent completes, read the updated `_concise_doc_findings.md` and
continue to Step 5.

**Then grep the findings file for any section carrying two `Classification:`
lines.** A real run produced entries reading `Classification: CUT` followed by
`Classification: KEEP`, because the reviewer appended rather than replaced. If
any survive, resolve each against `_reviewer_changes.md` — the reviewer's
verdict wins, since challenging the first pass is its whole job — before going
on. Sharded reviewers make this failure likelier, not rarer; the skill has them
write separate files for that reason.

---

## Step 5 — Handle UNIMPLEMENTED and CODE-DEFECT sections

For each section classified UNIMPLEMENTED:
- **Ask where the project actually keeps unfinished work before naming a
  destination.** `ideas.md` is the fallback, not the answer. A project with a
  `ROADMAP.md` usually has more than one bucket, and they are not
  interchangeable — the one this rule was written from has three, sorted by two
  questions: *has anyone DECIDED this should happen?* and *does a plan exist?*
  Decided with a plan is its queue; decided without one is its **backlog**;
  undecided is `ideas.md`. Read the project's own statement of this if it has
  one (`ROADMAP.md`, near its queue) and follow it.
- **The distinction that matters: `ideas.md` is the only bucket that is not a
  commitment.** Filing decided-but-unbuilt work there quietly abandons it, and
  it is the easiest mistake this command can make, because "not in the code" is
  the only thing it directly observes. When you cannot tell whether something was
  ever agreed, say so and let the user place it — do not default to the bucket
  that means "nobody promised this".
- Propose MOVING it, never deleting it, and include the move in Step 6.

### CODE-DEFECT sections become a PLAN, not a findings line

`_concise_doc_findings.md` is a transient — Step 0 deletes it on the next run. A
code defect recorded only there is a defect that survives until the next audit and
then vanishes. So write these somewhere durable, in the shape the thing that fixes
them can actually consume.

**Write one plan file** in `plans/`, named as `/new-plan` names them
(`plans/YYYYMMDD_HHMM <name>.md`), with **one numbered stage per finding**.

Give it a **status line as its second line**, so the project's gate can find it:

```
Status: DEFECTS OPEN - <n> stages
```

Without it the plan sits in `plans/` looking like a feature nobody has started,
and the only thing keeping the defects alive is whoever remembers them. A gate
that reads this line is what makes them unforgettable — the same reason the
inbox works. `/execute` flips it to `DEFECTS CLOSED` as the last stage lands.

Each stage states:

- the doc and the passage that records the obligation, quoted;
- what the code does instead, with the file and line — **verified by reading the
  code, not inferred from the doc's absence**;
- **an acceptance criterion**, which is the whole reason this is a plan and not a
  list: a bare file list has nothing to verify against, so nothing can tell
  afterwards whether the work was done.

**Do not touch the code yourself, at any point in this command** — a doc auditor
editing code is how a "tidy-up" changes behaviour, and it is why the plan exists.
But do not stop at the plan either: Step 8 hands it to `/execute`, which has the
review and the verification this command does not.

**Where the project has a protected `spec/` tier**, one more split. A CODE-DEFECT
against a *tier* rule is code work and goes in the plan as above. But if the tier
itself looks wrong — the rule is contradictory, unbuildable as written, or says
something was built that nobody built — that is not yours to settle.

**Write the entry yourself; do not merely recommend one.** Append it to the
project's LIVE inbox (its `CLAUDE.md` names the file; in Kelvox
`spec inbox.md`), which sits outside the guarded folder so anyone may
write it. A question you only mention in a findings file dies with that file —
Step 0 deletes it on the next run — and a question you only mention in chat dies
with the session. The inbox is where the architect looks, and the project's gate
is what re-raises it until it is answered.

Each entry carries, in this order:

1. a heading naming the contradiction;
2. the status line **`OPEN`** — an agent that has just found a defect never
   records it as decided;
3. what the tier says, quoted;
4. what the code does, with file and line, **verified by reading the code**;
5. the readings the evidence allows, as alternatives.

**No recommendation.** Where one reading is cheaper to adopt — "it was
deliberately deferred" always is — naming a preference is how a requirement gets
retired by whoever happened to write the entry. State the alternatives and stop.

Never edit the tier, and never resolve the disagreement by weakening the doc.
Then tell the user the entry is filed and that `/architect` answers it.

---

## Step 6 — Present findings and wait for approval

Present a summary to the user:
- What will be CUT from each file, with the specific section it duplicates
- What will be CONDENSED in each `## Optimizations and Features` section, with the merge target
- What will be moved to `ideas.md` (UNIMPLEMENTED sections)
- What FIX changes are needed
- **Every CODE-DEFECT, FIRST and separately** — the plan file written, one line per
  stage. These are the only findings here that are not about token cost, and they
  are the ones that matter most: the doc is right and the code is in breach. Do not
  bury them in a list of cuts. Say plainly that nothing in the plan has been acted
  on and that `/execute <plan>` runs it.
- Which Known Tasks are affected, and confirmation the trimmed doc still covers them

**Do not make any file changes until the user explicitly approves.**

---

## Step 7 — Execute approved changes and clean up

After user approval:
1. Apply all approved CUT, CONDENSE, FIX, and MOVE changes.
2. Run `git diff` on each modified doc file. For every removed section, verify it is genuinely covered by the section named in `Already covered by:`. For every CONDENSE, verify the merged entry preserves all distinct information from both originals. If anything looks wrong, stop and flag it to the user before continuing.

---

## Step 8 — Hand the code defects to `/execute`

An audit that files defects and walks away leaves the user to remember them.
Finish the loop.

**Only after Step 7's doc changes are applied and verified**, and only if Step 5
wrote a plan:

1. **Say what is about to run**: the plan file, one line per stage, and that
   these are code changes rather than doc edits. The user approved cuts, not a
   build — the scope changes here and they must see it change.
2. **Ask.** Then run `/execute <the plan>` on approval. `/execute` keeps its own
   gates: a stage touching authentication, authorization, crypto or a network
   transport still gets its reviewer and its pause, and this command does not
   waive that.
3. If the user declines, or does not answer, leave the plan in `plans/`. It is
   durable; that is why Step 5 wrote a file instead of a findings line.

**Two things do NOT go to `/execute`:**

- **A stage blocked on an inbox entry.** Where Step 5 filed a tier question, the
  code work behind it waits on the architect — `/architect` answers, and only
  then does that stage have a decided requirement to build against. Running it
  first means a builder picks the reading, which is the thing the inbox exists
  to prevent. Say which stages are blocked and on which entry.
- **A stage this machine cannot verify.** A defect in something needing hardware
  the session lacks — a Docker daemon, a device, a network — can be written here
  and not proven here. Say so rather than reporting it done.

Finally, re-run the project's gate. If it reports the inbox, confirm the entries
Step 5 filed now show there: a question the gate does not surface is a question
that will be missed.
