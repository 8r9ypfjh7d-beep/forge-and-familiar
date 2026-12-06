---
name: _execute-spec-tier
description: How /execute and /architect handle a project with a protected spec/ folder - the inbox and its history file, the junior architect, the architect of record, and the grant
---

# The theoretical tier, the inbox and the architect

**Loaded ONLY when a `spec/` folder sits beside the project's `CLAUDE.md`** —
by `/execute` at Step 6, mid-build, and by `/architect` when the owner calls
the architect outside a build. Most projects have none, and for those this
file must never be loaded and its rules never invented: no tier, no inbox, no
reader, no junior, no architect, no grant.

The two callers differ only in what triggers the run. `/execute` arrives at a
stage boundary with a build in flight, so its *keep building against the spec
as written* rule is live; `/architect` arrives with a non-empty inbox and
nothing being built. Everything below — the junior, the routing table, the
architect of record, the grant, the inbox conventions and the retirement — is
the same either way, and is written HERE and nowhere else. A caller that
restates it has made a second copy, and second copies drift.

If you are reading this in a project without that folder, stop — an
"architectural" question there is just a question, answered by `/execute`'s
ordinary Step 6 rules.

Everything below is the fourth kind of question and its route.

**Only where `spec/` exists — an ARCHITECTURAL question goes to the inbox, not
to the user and not to a guess.** *"The spec is wrong", "two rules contradict",
"this forecloses something", "the spec and the code disagree"* is a fourth kind
of question, and it has a defined route:

1. **Ask the junior architect first.** A fresh subagent, no build context, given
   the tier and the one question. Most of the time the answer is *"it does say
   this, here"* — a retrieval question wearing a defect's clothes, closed for
   the price of one agent. The orchestrator must NOT play this role: it is the
   most context-saturated agent in the run, and it will answer from memory
   instead of looking. Mid-stage it holds no grant, so the hook refuses it the
   tier exactly as it refuses everybody.
2. **If it confirms a real defect, it or the asker writes the entry** in the
   project's inbox (`spec inbox.md`) — outside the guarded folder, so
   anyone may write it. **Who writes an entry is not a routing input**; the
   table routes on what the entry SAYS. Threshold: *would I have called the
   architect about this?* If no, it is a tidy-up and does not go in. The entry
   opens with a status line and a new one is always `OPEN` — an agent that has
   just found a defect does not get to record it as decided. It goes in the LIVE
   inbox; `spec inbox history.md`, if the project has one, is never
   written by anybody but step 5's retirement.
3. **The stage keeps building against the spec AS WRITTEN**, never against the
   proposal. A proposal is not a decision, and the answer is often a third
   option neither party held.
4. **At the stop-for-review boundaries above — and only there — run the
   junior architect first, then the architect on whatever it left**, and
   neither when the inbox is empty. The junior APPLIES the entries that clear
   the routing table below and decides nothing; the architect decides the
   rest. Each amends the tier under a grant, in its OWN commit touching nothing
   else, and returns action items the workers implement. No agent judges
   urgency: an agent that has just found a defect always experiences it as
   blocking, so discretion there calls the architect constantly.

   **DO NOT INVENT RESTRICTIONS ON THE ARCHITECT.** Its limits are already
   defined and they are narrow: **it does not touch the code, and it does not
   touch the code documentation** — the module `.md` files beside their packages,
   and `architecture.md`. Those belong to the builders. **Everything in the
   theoretical tier is its own**: it DECIDES the open questions rather than
   referring them back, amends `spec/` and `VISION.md` (AC-0 and the private-key
   constraint included, on the tier's own discipline — in writing, dated, before
   the code that spends them), and updates the inbox's status lines.

   The failure this exists to stop, because it has happened: an orchestrator
   writing the grant narrowed it — "you may not decide the owner's own design
   questions, return a recommendation instead" — and handed the architect a
   brief that turned the one role empowered to settle things into another
   agent that defers. It reads like caution and it is not: referring a decision
   back to the owner is exactly what calling the architect was meant to avoid,
   and the owner then has to do the work twice.

   **Write the grant from the owner's words, and add nothing.** A restriction
   the owner did not state is not yours to add. If you believe one is genuinely
   needed, say so to the owner and let them put it in — do not write it into
   `.spec-unlock` yourself. And where the owner asks for *input*, that means
   the architect's REASONING alongside its decision, never a decision withheld.

   **POINT AT THE CHARTER; DO NOT RESTATE IT.** The architect's authority lives
   in the project's `CLAUDE.md`, in ONE place. Your spawn prompt says *"read
   `CLAUDE.md` for your role"* and then gives it only THE WORK — the inbox, the
   stage boundary, the build state, and which question the owner named. Never
   paraphrase what it may or may not do.

   This is the same rule the tier itself runs on: a second copy of a decision is
   a second thing to keep in step, and it drifts. A restated charter drifted
   *narrower within a single session* — which is how the failure above happened.
   If you find yourself typing a sentence about the architect's permissions,
   you are writing the second copy. Delete it and cite the first.

   **The report shape says DECIDED, never RECOMMENDED.** Ask for what it
   settled and why. A brief that asks for recommendations invites deferral, and
   an architect that defers is an expensive agent doing a cheap agent's job:

   ```
   AMENDED:      each file, what changed, and the defect or decision behind it
   DECIDED:      each open question settled — WHAT was decided and WHY
   FORECLOSES:   anything found that forecloses the next version
   ACTION ITEMS: what the builders must now do, by stage
   INBOX:        entries moved to APPLIED/DECIDED, and any left OPEN with why
   RETIRED:      entries moved to the history file, by title
   ```

5. **Retire what is settled, in the same pass.** After the junior, the verifier
   and the architect have run — before the next stage is dispatched — move every
   entry the tier no longer owes anything into `spec inbox history.md`.
   This step has no other owner, and see below for why it cannot be left to
   whoever next notices.

### Retiring a settled entry — the inbox is a QUEUE, not a ledger

The inbox is read WHOLE, and by the most expensive agents in the run: the junior
reads it to route, the architect reads it to decide, the verifier reads it to
check, and every builder that hits a question about the tier reads it looking
for an answer already settled. So a settled entry is not free storage — it is a
cost paid again at every boundary, by four agents, for something none of them
may act on.

**The evidence, because this rule replaces one that did not work.** The
convention has always said *"once `BUILT`, cut to a dated two-line pointer"*.
In the first inbox anyone had it fired **zero times in three days**: the file
went 100 lines → 23 KB → **85 KB across 17 entries**, and not one entry ever
reached `BUILT`. Sixteen sat at `APPLIED` or `SUPERSEDED` forever. A cleanup
rule keyed on a status nothing reaches is not a rule, and a cleanup step with no
owner is not a step.

**So retire on what the TIER owes, not on what the code owes.** An entry
retires when the architect is done with it:

| Status | Retire? |
|---|---|
| `APPLIED` — the tier is amended | **yes**, including `APPLIED; NOT built` |
| `BUILT` | **yes** |
| `SUPERSEDED by <entry>` | **yes** |
| `OPEN` | no — nobody has answered it |
| `DECIDED` — the owner ruled, the tier does not say it yet | no — the amendment is still owed |

`APPLIED; NOT built` retires because what is left is **builder** work, and the
inbox is not where builder work is tracked — the architect's ACTION ITEMS and
the plan's stages are. An entry kept as a reminder to a builder is in the wrong
queue, and it is the single reason this file grew without bound.

**How.**

- **Move the entry whole** — its argument, the owner's words, its dates, its
  `###` subsections — to the end of `spec inbox history.md`, newest last.
  **Do not summarise it on the way.** The argument is why the tier reads as it
  does; a précis written from memory is how a settled question gets re-opened.
- **Leave a dated two-line pointer in its place**, in reading order: where in
  the tier the rule now lives, and the commit. If code is still owed, the
  pointer says which stage owes it. A builder hitting the same question trips
  over the pointer exactly where the question arises — which is why the entry is
  pointed at rather than deleted.
- **Repoint what cited it.** Entries cite each other by POSITION (*"the entry
  above"*, *"supersedes the entry above"* — fifteen such phrases in the first
  inbox). A move breaks every one. Rewrite them to name the entry by its heading
  BEFORE moving anything, then `grep -n 'entry above\|entry below'` across both
  files and show what is left is correct.
- **Its own commit**, touching neither `spec/` nor code. Never fold a retirement
  into the architect's or junior's amendment commit: a reviewer reading either
  wants one of them, not both, and a 60 KB move buries a four-line spec change.

**Nothing else moves between the two files.** The history is append-only and is
never where a proposal is written. If a retired entry turns out unfinished, that
is a NEW `OPEN` entry in the inbox citing the historical one — never a move
back, which would make the history a second queue and put the same entry in two
places.

**Do not create the history file until a first entry retires.** An empty archive
is one more file every agent opens to find nothing.

**Two files, not a folder — and this is settled.** A folder of one-file-per-
suggestion with a `done/` subfolder looks like `plans/` and is the wrong shape:
a plan is addressed by name and run alone, while the inbox is read whole and
seeing the conflicts BETWEEN entries is the architect's whole job; its writers
are context-free subagents for whom appending to a known path is failure-proof
and inventing a non-colliding filename is not; entries amend, complete and
supersede each other far more than plans do; and they cite each other by
position, which survives one file and not many.

### Who applies an inbox entry — first match wins (only where `spec/` exists)

*Added 2026-09-05, after the first architect run: half its inbox was writing,
not deciding — a bound with its measurement quoted, a test that could not fail
replaced by two that could, a "not built" line that was no longer true — and a
senior model was spent transcribing them. The junior exists for that half.*

**Apply this mechanically, per entry. The junior does not score "how simple it
feels".** An agent holding an entry always experiences it as simple, the same
way an agent that has just found a defect always experiences it as blocking.
The senior rows come first so that a junior row is reachable only by an entry
that cleared every one of them.

| Condition (first match wins) | Who |
|---|---|
| The entry leaves open a question or a choice about what the TIER says — to the architect, or to nobody — two values, two placements, a "worth deciding", an option it does not itself close, anywhere in it. A choice about the code or the UI where the tier already fixes the words is the builders' and does not match. A closing *"if the architect prefers otherwise"* is deference, not a choice | **senior** |
| The change touches `VISION.md` or any Hard Constraint | **senior** |
| The change touches anything the project's spec index lists under "What only the architect of record changes" — that list, the junior's charter and the grant rule included | **senior** |
| It changes the Known Task's stage order or a stage's scope | **senior** |
| It changes a value the tier already holds — a number, a name, a rule, or what an existing word means — rather than adding one it lacks | **senior** |
| The entry's exact text and place do not follow from what it states without a choice — the junior may look up the place and write the text the entry already fixes, never pick between two | **senior** |
| Adding a number to an existing numbers table, with its measurement or derivation quoted in the entry | **junior** |
| A test description in the Known Task — replacing one that cannot fail with ones that can | **junior** |
| A Code files pointer, a link or path fix, or a "not built" line that is now false | **junior** |
| A rename the tier itself already flags as a collision | **junior** |
| A table row that restates a rule already true elsewhere in the folder, citing where | **junior** |
| The entry proposes no text for the tier — a constraint on a stage, a rule for the client, a duty for the server — so there is no place a junior could write to. The senior decides whether the tier must say it | **senior** |
| Otherwise | **senior** |

**There was a PROVENANCE row and it is gone — this is the evidence against it.**
It read *"the entry was not written by the reader → senior"*, and it fired on
**10 of 10** real entries in the first inbox anyone had, including the two the
junior was created for. Builders and orchestrators write nearly every entry;
they are the ones building and hitting defects. The row detected MOTIVE, but
what a self-dealing author can actually GET through the junior is already
bounded by CONTENT — every junior-reachable change is a number added with its
derivation shown, a test description, a pointer, a flagged rename, or a
restatement citing its source, and none of those reverses a decision. The
backstop is the senior reading every junior commit. The concession, stated
rather than discovered: a number a builder chose and the junior transcribed has
been seen by nobody holding the whole folder for one stage — accepted because
the alternative was a senior model transcribing the same number to the same
result, and because bounds in a tier like this refuse rather than truncate, so a
wrong one is visible.

**A project whose spec index has no "What only the architect of record
changes" section has no junior — and since the `## The architect` block exists,
so does a junior row reading `NONE`.** Every entry is the senior's, which is the
behaviour before this table existed and the safe default. `/protect-spec` writes
that section; a project that grew its tier earlier adds it under a grant.

**The junior applies. It never decides.** If applying an entry means choosing
between two readings, that is the second row, whoever wrote the entry. It
prints, per entry, the row that decided it, before writing a byte. An entry it
applies gets an amendment note dated and signed *"junior, from inbox entry
<title>"*, and its status line reads `APPLIED <date> <commit> (junior)`. An
entry it leaves gets one line: `OPEN — senior: <row>`.

**The junior ADDS to an entry; it never removes or rewrites what an author
wrote.** Before applying an entry it may COMPLETE it — quote the passage, name
the section, write the exact row or sentence the entry already fixes — as a
dated addition below the author's text, signed *junior*. That is retrieval and
transcription. An entry's questions and alternatives are what route it to the
senior, so deleting or softening one is the one way left to move an entry across
the table, and it is closed by rule: additions only. If completing an entry
means choosing — which value, which place — the entry has left a question, and
the first row has it.

**One question per entry.** An entry whose parts route differently is senior as
a whole. Write each finding as its own entry, or the one undecided part drags
the settled ones with it.

**The junior's grant is the standing one in the project's `CLAUDE.md`**, given
by the owner when the role was created; the orchestrator copies those words into
`.spec-unlock` for the junior run and deletes the file after, exactly as for the
architect. The architect's grant stays per conversation. Spawn the junior the
way the architect is spawned: *"read `CLAUDE.md` for your role"*, then the
inbox, the boundary and the build state — never a restatement of what it may do.

### PASS THE MODEL. Never let either role inherit one

**Both spawn paths default to the CALLER's model when `model` is omitted** — the
`Agent` tool for a subagent, `create_session` for a session the owner will talk
to. So an orchestrator running on Opus silently spawns an Opus architect, and
nothing in the run says so. That happened on 2026-09-09: three architect runs on
one project, all three the wrong model, and the owner found it rather than the
harness.

- **The project names both, in one block.** Read its `CLAUDE.md` for
  `## The architect` — a two-row table, architect of record and junior
  architect, each with a model id. Neither is a preference to re-derive, and
  neither is yours to pick. **A junior row reading `NONE` means the project has
  no junior**: skip the junior run entirely and send every entry to the
  architect. Do not spawn one anyway "to be safe" — a project that said NONE
  said it on purpose.
- **No block yet?** Some projects predate it. Fall back to the two older
  signals — the holder named in the `CLAUDE.md` prose, and the junior's model in
  its charter in the spec index — then say in the run's report that the project
  needs the block, and which models you used. An unstated model is one nobody
  can audit afterwards.
- **Model ids come from the environment preamble**, not from memory. Do not
  guess a marketing name, and do not carry one project's answer to another: the
  holder is chosen per project, for that project's reasons.
- **Spawned the wrong one?** Stop it — archive the session, or discard the
  subagent's output — and spawn again rather than letting two run. Then tell the
  NEW one that a previous run of its role was on the wrong model, so it weighs
  those conclusions as a colleague's work to check rather than as settled. A
  decision inherited unexamined from the wrong model is worse than no decision,
  because it arrives wearing the tier's authority.

This applies to the VERIFIER below too, which names sonnet for a reason and
must be passed it rather than inheriting whatever the caller happens to be.

**After the junior's commit, the VERIFIER (sonnet, fresh, no write tools)
checks each applied entry against one question:** does the diff do exactly what
the AUTHOR wrote, and is any junior addition a restatement of that and nothing
more? A "no" reverts that entry to OPEN before the senior is
spawned. **The senior reads every junior commit since its last run before it
reads the inbox**, and reverts a wrong one with a note. Widen the junior rows
only after boundaries with zero such reverts; the rows above are the starting
set, not the ceiling. And the table is for entries: it does not license an
orchestrator to hold a build because an entry landed on a senior row — the
stage keeps building against the spec as written, as step 3 says.

Nobody but the architect — and the junior architect, for entries that clear the
table above — writes `spec/` or `VISION.md`. The hook enforces it, so
an agent that tries gets a refusal rather than a silent edit — which also means
**Step 6's offer to "fold the answer into `VISION.md`" needs a grant** where the
folder exists, and is an action item rather than something you do in passing.
