---
description: Call the architect to answer what the theoretical tier's inbox is holding - junior first, the owner's grant verbatim, senior on the rest
---

Call the architect to answer what the theoretical tier's inbox is holding.

Use when the inbox has `OPEN` entries and you are at a stage boundary, when the
project's gate names open entries, or when the owner asks for the architect by
name. `/execute` calls the same machinery at its own stage boundaries; this is
the door for when you are not mid-build.

**This command decides nothing itself.** It routes, it carries the owner's
grant, and it gets out of the way.

---

## Step 0 — Is there a tier, and is there anything to answer?

1. `ls <project>/spec/`. **No `spec/` folder beside the project's `CLAUDE.md`
   means no tier**, so there is no architect and nothing here applies. Say so
   and stop.
2. Read the project's inbox — the file its `CLAUDE.md` names as the LIVE inbox.
   Collect every entry whose status line is `OPEN`, **and every entry with no
   status line at all** — an entry nobody gave a status is not a settled one,
   and a checker matching only `OPEN` reports "nothing open" over it. (A project
   whose gate already does this can just be run.)
3. **Empty inbox → stop. Do not call anybody.** The architect runs at a stage
   boundary on a non-empty inbox and not otherwise. Running it on nothing trains
   everyone to ignore it.

Report what you found before going on: how many entries, and their headings.

---

## Step 1 — Load the tier skill and follow it

**Load the `_execute-spec-tier` skill now.** It owns this whole route and is the
one place it is written: the junior architect and the first-match "who applies
an inbox entry" table, the architect of record, the grant, the inbox
conventions, and the retirement of settled entries into the history file.

Do not reconstruct any of it from memory, and do not restate it here. Those
rules were written after specific failures and a remembered version drops the
parts that cost something — which is the same reason the skill tells you to
point the architect at its charter rather than paraphrase it.

Two things that are this command's own, because they differ from the `/execute`
path the skill assumes:

- **There is no stage boundary to wait for.** You are already at the moment the
  skill's boundary rule describes; the non-empty inbox from Step 0 is the whole
  trigger.
- **There is no build in flight**, so nothing is "building against the spec as
  written" while you wait. That rule still binds anyone who resumes a build
  before this finishes.

---

## Step 2 — Close it out

The skill covers what the architect does. When it returns:

1. Confirm each answered entry's status line was updated in the inbox
   (`DECIDED <date>` and what it decided). An entry left `OPEN` after the
   architect answered it will be re-asked next time, and the gate will keep
   raising it.
2. Confirm `.spec-unlock` is gone.
3. Re-run the project's gate so its inbox check reflects the new state.
4. Report to the owner: what was decided, what it amended, and **the action
   items the code now owes** — separately and plainly, because those are work
   nobody has done yet.

If the action items are code work, say which plan carries them and that
`/execute <plan>` runs it. Where the project's gate reads a
`Status: DEFECTS OPEN` line, a newly-unblocked stage belongs in a plan carrying
one, so the work is re-raised every run rather than remembered.

**Do not run `/execute` from here.** This command's job ends when the tier is
answered; building on the answer is a separate decision with its own gates.
