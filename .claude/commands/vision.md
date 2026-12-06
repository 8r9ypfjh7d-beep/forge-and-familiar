---
description: Write or update the project's VISION.md — purpose, priorities, non-goals, tradeoff defaults, and hard constraints.
---

Create the project's `VISION.md`, or sync an existing one with what the project
has actually become.

`VISION.md` is the **answer key for direction-level questions** — the ones a plan
cannot settle because they are about what the project is for, not how a stage is
built. `/execute` reads it so a "should this support
multiple users?" gets answered from the file instead of stopping the build to
ask.

That is the test for every line in it: **would this settle an argument?** A
section that could not be used to answer a real question during a build is
decoration — cut it. Aim for one to two pages.

It is not a roadmap (`ROADMAP.md` — ordering), not an architecture doc
(`architecture.md` — how it is built), and not an idea list (`ideas.md`).
`VISION.md` lives at the project root.

---

## Step 0 — Decide which job this is

**First: is `VISION.md` protected in THIS project?** It usually is not. One
`ls <project>/spec/` decides it, because the guard is conditional — the hook
treats `<root>/VISION.md` as tier only where a `spec/` folder sits beside that
root's `CLAUDE.md`.

- **No `spec/` folder** → `VISION.md` is an ORDINARY file. This is the normal
  case and the rest of this command runs unchanged. Write it freely.
- **A `spec/` folder** → `VISION.md` is inside the protected tier, and this
  command is the odd one out: its own output IS the guarded file, so neither
  "skip it" nor "out of scope" is the answer. A `PreToolUse` hook refuses the
  write without a `.spec-unlock` holding the owner's words, and the tier is the
  ARCHITECT's to write. Ask the owner for the grant before drafting, and say
  plainly that this file is theirs to authorise. Do NOT compose the grant
  yourself or narrow it — see `protect-spec`'s `.spec-unlock` template, which
  exists because an agent once invented restrictions on the architect.

- **No `VISION.md`** → create it (Steps 1–3).
- **It exists** → sync it (Step 4).

Either way, first read the project `CLAUDE.md`, `README.md` if there is one,
`ROADMAP.md` if there is one, and skim `plans/done/` filenames. Most of the
vision is already implicit in what has been built and planned — arrive with a
draft, do not start from an empty interview.

**Read `~/prog/projects/InOutGui/VISION.md` first** — it is the house example of
this file done well: a one-paragraph core idea, features listed *in priority
order*, named competitors with what they do and don't do, the business model,
and the moat. Match that voice — concrete, opinionated, no hedging.

Two things in this repo are *not* this file, in case they turn up as
precedent: `CommandVault/first vision.md` is an early architecture sketch
(components, data model, tech stack — that belongs in `architecture.md`), and
`Kelvox/visions/` is a folder of option explorations comparing approaches. A
vision states what the project is for; neither of those does.

---

## Step 1 — Draft from what exists

Write a first pass yourself from the material above. Mark anything you inferred
rather than read with a `?` so Step 2 can confirm it.

The point of drafting first: the user corrects a concrete claim far faster than
they answer an open question.

---

## Step 2 — Ask only what the draft cannot settle

Batch the questions into **one message, at most five**, each with your
recommendation so a one-word reply is enough. Ask about the axes that actually
recur mid-build:

- **Purpose** — what is this for, in one sentence?
- **Users** — who is it for? (often: the user alone — say so, it settles a lot)
- **Priority order** — of the features that exist or are planned, which comes
  first when two conflict?
- **Non-goals** — what should this never grow into?
- **Tradeoff defaults** — the standing tiebreakers: simplicity vs.
  configurability, speed vs. clarity, breadth vs. depth, new dependencies,
  backwards compatibility.
- **Hard constraints** — platforms, privacy, offline, "never touches X".

Do not ask about anything a plan or `CLAUDE.md` already answers.

---

## Step 3 — Write the file

**Core sections — always present.** These are the ones the execute skills read.

```markdown
# <Project> — Vision

## Core Idea
One paragraph. What this exists to do, and what it replaces or avoids.

## Users
Who uses it and in what setting. Say "just me" if that is the truth — it is a
real constraint and it settles questions about polish and generality.

## Priorities
Numbered, most important first. When two of these conflict mid-build, the
lower number wins — that is the point of the ordering.

## Non-Goals
- Explicit things this project should never become or absorb.

## Tradeoff Defaults
| When these conflict | Default | Why |
|---|---|---|
| e.g. simplicity vs. configurability | simplicity | one user, one workflow |

## Hard Constraints
- Things that are never traded away, whatever the plan says.

## Direction
Where this is heading over the next few phases — the shape, not the schedule.
The schedule is `ROADMAP.md`'s job.
```

**Product sections — add these when the project is for other people**
(published, sold, or community-facing). Skip them for a personal tool; an empty
business-model section settles nothing.

```markdown
## Competitors
Per competitor: what they do, and what they don't do — the gap is the argument
for this project existing.

## Business Model
Free tier vs. paid, and what specifically is paid for.

## Moat
Why this stays hard to displace once it works.
```

State every entry flatly, no hedging: a vision that says "it depends" answers
nothing. Where the user was genuinely undecided, write the default you chose and
mark it `(provisional)` rather than leaving the question open.

**The two sections most often missing** are `Non-Goals` and `Tradeoff Defaults`
— the InOutGui file has neither. They are what let a build answer "should we add
X?" with *no*; without them a vision can only ever say yes. Never ship the file
without both.

---

## Step 4 — Sync an existing file

Read it against what the project now is:

- **Contradicted** — a non-goal that has since been built, a priority the code no
  longer follows. Show the user the contradiction and ask which way it goes:
  the file is wrong, or the code drifted.
- **Missing** — a direction question that came up in a recent build (check
  `plans/.run-log.md` and recent plans' Open Questions) and is not covered. Add
  it, with the answer that was given.
- **Wrong file** — architecture, data models, or tech-stack lists that drifted
  in. Move them to `architecture.md` rather than deleting the content.
- **Decoration** — a line that would not settle any argument. Cut it.

Present the changes before writing them.

---

## Step 5 — Finish

Write the file, tell the user what changed, then commit it — one imperative
line, ≤50 chars.

If `CLAUDE.md` has a documentation-files section, add a `VISION.md` entry to it
so future sessions know the file exists.
