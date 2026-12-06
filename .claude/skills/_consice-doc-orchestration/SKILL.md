---
name: _consice-doc-orchestration
description: The parallel lane of /consice-doc - batching docs by directory, the within-file worker, the manager's cross-file CUT arbitration, code-defect verification fan-out, and the sharded reviewer
---

# The parallel lane

**Loaded by `/consice-doc` when Step 1's inventory returns more than eight docs
to audit.** Below that, read them inline — the fan-out costs more to set up than
it saves, and a manager that has read every doc itself makes better cross-file
calls than one reading summaries.

The command's Steps 0, 1, 3, 5, 6 and 7 stay where they are and are the
manager's. This lane replaces **Step 2** and shards **Step 4**.

---

## What may be parallelised, and the one thing that may not

Classification is per-section, and most classes are decided by looking at one
file: KEEP, FIX, CONDENSE, and the UNIMPLEMENTED/CODE-DEFECT question. Those
fan out.

**CUT does not.** Its definition is *"redundant: already conveyed in this file,
OR is a full explanation that belongs more appropriately in another file"*, and
the findings format demands `Already covered by:`. A worker holding one doc
cannot see the other copy. Give CUT to isolated workers and you get one of two
silent failures, both worse than not running the audit:

- Each holder of a duplicated pair says KEEP, because in *its* file the content
  is load-bearing. Nothing is cut and the audit reports success.
- Each says CUT, because each can tell the content is generic. Both copies go
  and the explanation exists nowhere.

So the split is: **workers propose, the manager disposes.** A worker never
writes `Classification: CUT`. It writes `DUPLICATE-SUSPECT` and names where it
thinks the content belongs. Only the manager, holding every worker's report,
turns those into CUT or KEEP.

---

## P1 — Batch by directory

Group the scan's doc list by containing directory, one worker per directory.
Not one worker per doc: docs in a package are the ones most likely to duplicate
each other, and a batch owner catches those inside its own batch without
escalating. A directory with many docs may split, but never so that two workers
hold docs from the same package.

Keep batches to roughly five docs. Hand each worker its batch as explicit
paths — never a glob, never "the docs under X" — so a file added mid-run does
not silently join someone's batch.

---

## P2 — The worker

One subagent per batch, all spawned in one message so they run concurrently.
Sonnet is enough; this is reading and classifying against a fixed rubric.

Every worker is **read-only**. It edits no doc, and it does not touch
`_concise_doc_findings.md`. N agents appending to one file clobber each other,
and a doc auditor that also edits is how a tidy-up changes meaning. Each writes
`_findings/<directory-slug>.md`; the manager concatenates.

The worker prompt must carry, in full:

- its batch, as explicit paths;
- the classification rubric from `/consice-doc` Step 2 **including** the
  "'Unimplemented' has three causes" table — a worker without it defaults every
  disagreement to UNIMPLEMENTED, which is the class that quietly deletes a
  requirement;
- the `## Optimizations and Features` guard — entries there are never plain CUT;
- the Non-Documentation Files list and the protected-tier exclusion, so a worker
  cannot classify something Step 0 already ruled out of scope;
- **the CLAUDE.md Documentation Files index**, which is how a worker gets a map
  of every other doc without reading them. It is what makes a
  `DUPLICATE-SUSPECT` flag worth anything: the worker can say *"this reads like
  it belongs in `core/records/records.md`"* because the index says what that
  file is for;
- the instruction that CUT is not its call, and `DUPLICATE-SUSPECT` is.

Worker output, per section:

```
### <section name>
Classification: KEEP | FIX | CONDENSE | UNIMPLEMENTED | CODE-DEFECT | DUPLICATE-SUSPECT
Reason: <one sentence naming what makes it so>
Belongs in: <the doc it looks like it belongs in — DUPLICATE-SUSPECT only>
Merge target: <the entry it merges with — CONDENSE only>
```

---

## P3 — The manager arbitrates CUT

Concatenate the worker files into `_concise_doc_findings.md`, then take every
`DUPLICATE-SUSPECT` and decide it. This is the step that needs the whole
picture, and it is the manager's alone.

For each one, read the named target section. Then:

- The target covers it in full, and cutting blocks no task → **CUT**, with
  `Already covered by:` naming the target section.
- The target does not actually cover it — the worker guessed from the index
  rather than from the file → **KEEP**. Say so; a wrong guess here is the
  failure the flag exists to make visible rather than to hide.
- **Both sides of a pair are flagged** → this is the case that needs a decision
  rather than a rule. Keep the fuller one, cut the other, and record which is
  which. Never cut both; never leave both on the grounds that each worker
  wanted its own.

A `DUPLICATE-SUSPECT` that reaches Step 6 undecided is a bug, not a finding.
Resolve every one.

---

## P4 — Verify code defects in parallel

Step 5 requires each CODE-DEFECT be *"verified by reading the code, not inferred
from the doc's absence"*. That is per-finding and independent, so fan it out:
one subagent per CODE-DEFECT, spawned together, each answering one question —
**does the code do what this passage says, or not?** — with the file and line it
read.

Give it the quoted passage and nothing else about the finding. A verifier told
"this is a defect, confirm it" confirms it.

A finding that comes back unconfirmed is not a defect. Drop it to FIX (the doc
is stale) or KEEP, and say the verification changed it. This is the step that
stops a plan file filling with obligations the code already meets.

---

## P5 — Shard the reviewer

Step 4's reviewer takes the same batching: one reviewer per directory, each
reading only its batch's docs and its batch's findings, applying the same guards
in the same order.

**Reviewers do not write into `_concise_doc_findings.md`.** The single-reviewer
version told it to *"update the Classification lines only"*, and a real run
produced entries with two:

```
### The stack
Classification: CUT
Classification: KEEP
```

leaving whoever read it next to choose. One reviewer made that ambiguous; N
sharded reviewers writing into one file make it corrupt. Each writes
`_reviewer/<directory-slug>.md` with only the entries it is changing. The
manager merges them into `_reviewer_changes.md` for the user, and applies each
reclassification by **replacing** the Classification line — then greps for any
section carrying two, and fails loudly if one survives.

---

## What stays serial, and why

- **Step 1's inventory** — one script, and the user must see its whole output.
- **Step 3's Known Tasks check** — one file, read once, against all findings.
- **Step 5's plan file** — one plan, one stage per verified defect. Written by
  the manager, because stage order is a judgement across findings.
- **Steps 6 and 7** — approval is the user's, and applying edits is the
  manager's alone. Workers were read-only precisely so this is the only writer.

---

## Cleanup

`_findings/` and `_reviewer/` are scratch. Delete both at the end of Step 7,
alongside the two files Step 0 already removes. None of the four should be
committed — if the project tracks them, say so once and offer a `.gitignore`
line; a transient the command deletes on its next run has no business in
history.
