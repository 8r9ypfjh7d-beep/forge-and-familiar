---
description: Give a project a protected spec/ folder — the theoretical tier only the architect may write, guarded by a hook
---

Set up the two-tier documentation split in a project: a **`spec/` folder** that
the code is built against, writable only under the owner's grant, plus the inbox
and the rules that make it work.

---

## Step 0 — This is the OWNER'S decision, and only theirs

**Never run this because a project looks like it could use one.** Not as a
side effect of another task, not because a project has a lot of design
documents, not because another project has one. If the owner has not asked for
`spec/` in this project, in this conversation, stop here.

If you were invoked automatically or inferred the need: say so, and stop.

### Say what it costs before creating anything

The owner may want it anyway. Say these plainly first, and wait:

- **Every spec edit needs a grant.** A `.spec-unlock` file with the owner's
  words, created for the change and removed after. That is friction on purpose,
  and it is felt on every small fix.
- **The architect is expensive.** Referrals are batched to stage boundaries for
  that reason, which means a spec defect found mid-stage is not fixed mid-stage —
  the code is built against the spec as written and may need rework.
- **A second place to keep true.** A tier that drifts from the code is worse
  than no tier, because it is believed.

### Where it is actively HARMFUL — say so if you see it

- **Docs derived from the code.** If a project's `.md` files describe what the
  code does (a utility library, a generated API surface), protecting them makes
  them rot: they must follow the code, and this rule forbids that.
- **One agent, no second writer.** The protection exists because a busy agent
  rationalises a tidy-up. With no concurrent writers there is nothing to guard.
- **An ASPIRATIONAL spec.** If the folder would hold what the project wishes
  were true, the code ends up answering to fiction. A spec is an obligation the
  code owes, not a wish.

If any of these fit, say so and recommend against. The owner may still say yes.

---

## Step 1 — Read what already exists

The project probably has design documents already; this is usually a **promotion,
not a creation**. Read its `CLAUDE.md` and list the `.md` files, then ask the one
question that sorts every document:

> **When this document and the code disagree, which one is wrong?**

- **The code is wrong** → the document is theoretical. It goes in `spec/`.
- **The document is wrong** → it stays where it is. Module docs and
  `architecture.md` are practical *by authority*, however much reasoning they
  carry — a module doc that cannot argue its own design is useless.

Propose the split, file by file, and get it confirmed. Do not guess: a document
moved into the tier by mistake becomes unwritable by everyone but the architect.

---

## Step 2 — Create the tier

1. `mkdir spec` (or `git mv` the confirmed documents into it — **a rename with
   no content change**, one commit, `git diff -M` showing renames).
2. Rewrite every reference to the moved paths. `grep` for the old paths
   afterwards and show the count is zero — a stale link is the failure mode
   here, and relative links inside moved files gain a `../`.
3. Write **`spec/spec.md`**, the index: the authority sentence, which questions
   this tier answers versus the practical one, what is in it, who may write it,
   and where a defect goes instead. Point at the subject indexes; do not restate
   their decisions — a second copy of a decision table drifts.
4. Create **`spec inbox.md`** at the project root, **outside** the folder
   so anybody may write it. Its conventions: one `##` per proposal, newest last,
   and a mandatory status line (`OPEN` / `DECIDED <date>` /
   `APPLIED <date> <commit>` / `BUILT <date> <commit>` /
   `SUPERSEDED by <entry>`). A new entry is always `OPEN`.
5. Say in those conventions that the inbox is a **queue, not a ledger**: an
   entry the tier no longer owes anything — `APPLIED`, `BUILT` or `SUPERSEDED` —
   moves WHOLE into a sibling **`spec inbox history.md`** and leaves a
   dated two-line pointer in its place, naming where in the tier the rule now
   lives and which stage still owes code, if any. **Do not create the history
   file now** — an empty archive is a file every agent opens to find nothing. It
   appears the first time an entry retires, and `/execute`'s
   `_execute-spec-tier` skill is the only owner of the move, at the stage
   boundary where the architect runs.

   Two things this must NOT be, both learned the expensive way:

   - **Not keyed on `BUILT` alone.** The first project to run this arrangement
     wrote exactly that rule and it fired zero times in three days, while the
     inbox went from 100 lines to 85 KB — because an entry stalls at `APPLIED`
     the moment the tier is amended and the code lags, which is nearly always.
     What is left then is BUILDER work, tracked by the architect's action items
     and the plan, not by the architect's own queue.
   - **Not a folder with a `done/` subfolder**, however much it resembles
     `plans/`. A plan is addressed by name and run alone; the inbox is read
     WHOLE, and seeing the conflicts BETWEEN entries is the architect's job. Its
     writers are context-free subagents, for whom appending to a known path is
     failure-proof and inventing a non-colliding filename is not. And entries
     cite each other by position, which survives one file and not many.

---

## Step 3 — The rules, in the project's `CLAUDE.md`

Add a section covering, in the project's own voice:

- **the authority line** — when a document and the code disagree, which is wrong;
- **reading is free, writing needs a grant**, and that a hook enforces it;
- **the architect of record** — the owner designs; the architect writes the
  drawings, keeps them coherent and refuses what contradicts. Chosen for
  **capacity**, not authority: changing one rule means holding the whole folder
  in view;
- **`## The architect` — the block every command reads** (below). It names the
  models and says whether there is a junior at all. One place, one format, and
  the only place either is named;
- **a defect goes to the inbox**, and the stage keeps building against the spec
  as written — never against its own proposal;
- **the architect runs at stage boundaries** on a non-empty inbox, and not at
  all when it is empty. No agent judges urgency: one that has just found a
  defect always experiences it as blocking;
- **a settled entry leaves the inbox** for `spec inbox history.md`,
  leaving a dated pointer — so the inbox stays the list of what is still open
  rather than everything ever found.

### The `## The architect` block

Every project with a tier carries this in its `CLAUDE.md`, verbatim in shape:

```
## The architect

| role | model | id |
|---|---|---|
| architect of record | <name> | <model id> |
| junior architect | <name, or NONE> | <model id, or ->|

<One line on why the holder is the holder — capacity, cost, whatever it is.
 A fact about who is best placed today, not a promise about a name.>
```

**Why a block and not a sentence.** Both spawn paths inherit the CALLER's model
when one is not passed, so a model nobody states is a model nobody can audit —
and three architect runs went out on the wrong one before the owner, not the
harness, noticed. A table is greppable; a sentence in a paragraph is not.

**`NONE` in the junior row means the project has no junior**, and every inbox
entry goes to the architect. That is the safe default and the right choice for a
tier under a few weeks old, or for a project small enough that a split costs more
than it saves. It is stated rather than inferred: before this block, "no junior"
was signalled by an ABSENT section in the spec index, which nobody notices.

**The block owns the MODELS. The tier owns the REMIT.** What the junior may
change stays in `spec/spec.md`'s charter, inside the guarded folder, so the
junior cannot widen it. Which model plays the role is operational and belongs
where an orchestrator can read it without a grant.

---

## Step 3b — Write the `.spec-unlock` TEMPLATE into the project

The grant is a file the owner's words go into. **Leaving an agent to compose
that file is the hole in this whole design**, and it has been walked into: an
orchestrator writing the grant added a "what this does NOT authorise" section of
its own invention, and handed the architect a brief that turned the one role
empowered to settle questions into another agent that referred them back. The
owner had to catch it and say *"don't restrict the architect"*.

So the file is a TEMPLATE with exactly one slot, committed at
`<project>/.spec-unlock.template`, and the rule is that an agent fills the slot
and writes nothing else. Create it with this content, adjusted only for the
project's own role names:

```
Granted by the owner, <date>, in the conversation that makes the change.

THE OWNER'S WORDS, VERBATIM — the only part an agent fills in:

    <paste exactly what the owner said. Nothing added, nothing summarised,
     nothing "clarified". If they did not say it, it does not go here.>

WHAT THIS AUTHORISES

Everything in the theoretical tier: deciding the open questions in the inbox
rather than referring them back, amending spec/ and VISION.md, and updating the
inbox's status lines.

THE ARCHITECT'S RESTRICTIONS, WHICH ARE THE ONLY ONES THAT APPLY

Not the code. Not the code documentation — the module .md files beside their
packages, and architecture.md. Those belong to the builders.

NO OTHER RESTRICTION GOES IN THIS FILE. An agent that believes one is needed
says so to the owner and lets the owner add it.

Delete this file when the architect run is finished.
```

Say to the owner, when you create it, that the template exists to stop an agent
narrowing their own grant — and that if they *want* a narrower one, they write
it themselves, in the slot, in their words.

---

## Step 3c — Write "What only the architect of record changes" into the spec index — OR LEAVE IT OUT

`/execute`'s Step 6 has a **junior architect**: a cheaper model that APPLIES
inbox entries clearing a first-match routing table, and decides nothing. The
table's generic rows live in the command. The rows that name THIS project's
invariants live in the tier, in `spec/spec.md` (or the folder's index), under
exactly this heading — inside the guarded folder on purpose, so the list of what
the junior may not touch is not something the junior can widen.

**Omit the section and the project has no junior**: every entry goes to the
architect, which is the safe default and the right choice for a tier under a
few weeks old. The rows are learned from the first architect runs — in the
project this was built from, the first run's inbox split four to two between
deciding and writing, and the two were only known afterwards. Do not guess them
before that run.

When the owner wants it, write it with them from Step 1's sorting. Template:

```
## What only the architect of record changes

`/execute`'s "Who applies an inbox entry" table routes an entry to the junior
architect only when it clears every senior row — and one of those rows is this
list. An entry routes to the architect if the change touches any of:

- <the project's named invariants — e.g. an AC-0-style concession, a
  private-key rule — and every file that quotes them>
- <any record kind, signed-payload field, signing framing, wire format or
  stored-data shape>
- <who may sign, write, read, carry or serve anything>
- <a Decision cell in any Settled / Decided table>
- <any check the tier asks to be run on every change — e.g. "does this
  foreclose the next version?" — answering anything but "not touched">

What that leaves the junior, today: <the concrete kinds of edit, from the
generic junior rows, as they occur in THIS tier>.

The junior architect is fresh, at high effort, with write tools — the MODEL is
in CLAUDE.md's `## The architect` block, not here, so it can be changed without
a grant. It applies what an entry states and decides nothing; its standing grant
is in CLAUDE.md, "The architect holds the pen".
```

Then fill the junior row of Step 3's `## The architect` block, and add the
junior's paragraph to that section — "applies and never decides", and **the
owner's words as its standing grant**, which the orchestrator copies into
`.spec-unlock` for a junior run. The same rule as Step 3b: the owner's words,
nothing added.

**Leaving this section out?** Then the junior row of the block reads `NONE`, and
the two say the same thing in two places on purpose: one for a reader, one for
the command that has to route without reading the tier.

## Step 4 — The guard needs NOTHING installed, and here is why

`prog/.claude/hooks/spec-guard.sh` is already deployed and **generic**: it fires
only where a `spec/` folder sits beside a `CLAUDE.md`, so it protects the new
folder the moment it exists and costs every project without one about 20 ms.

Two things to check rather than assume:

- **The project must be under `prog/`.** Claude Code loads project hooks from the
  repo root a session opened, and that root is `prog/` — its sub-projects are
  folders, not repos. A project outside `prog/` gets the prose and no
  enforcement; say so plainly rather than implying protection it does not have.
- **`.spec-unlock` must be gitignored.** `prog/.gitignore` already carries
  `**/.spec-unlock`. A committed grant is a permanent one nobody asked for.

Then **prove it**, do not assume it:

```
bash "projects/claude code/hooks/spec-guard-test.sh"
```

and confirm a write to the new folder is actually refused — one `Edit` against a
file in it should come back exit 2 with the message naming the inbox.

---

## Step 4b — Wire the gate, or the project gets conventions and no enforcement

The guard stops a *write* to the tier. It does nothing about the two things a
tier project then has to remember: an inbox entry nobody answered, and a plan
carrying code defects nobody fixed.

**A convention with no trigger measures memory.** "The architect runs at every
stage boundary" was missed at three consecutive boundaries — not because anyone
disagreed with it, but because nothing ASKED. It stopped being missed the day a
script printed it where every commit already looks.

So point the project's own gate at the shared script:

```bash
TIER_GATE="$(dirname "$ROOT")/claude code/commands/tier-gate.sh"
if [ -x "$TIER_GATE" ]; then
  "$TIER_GATE" "$ROOT" || FAILED=1
else
  echo "FAIL  tier-gate.sh not found — the inbox and the defect plans went UNCHECKED"
fi
```

Call it, never copy it. Its inbox parser has two bugs' worth of hard-won
behaviour in it — accepting any spelling of a status, and counting entries with
NO status at all — and a copy is where those get re-learned.

**If the project has no gate script yet**, say so rather than inventing one: a
gate is the project's own build and test story, and `tier-gate.sh` is a section
of it, not a substitute. Running it by hand is better than not running it.

---

## Step 5 — Report

Say what moved, what the guard now protects, who the architect is, and — if the
project sits outside `prog/` — that the rule is prose there and not enforced.

**Do not commit without the owner's say-so**: this touches `CLAUDE.md` and moves
documents, and the move is the kind of thing they will want to look at first.
