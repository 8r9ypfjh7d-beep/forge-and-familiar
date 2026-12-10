---
name: retro
description: "Retrospect on a coding session - friction points and missed checks - and propose exact fixes to the agent's environment (project files, checks, or the kit). Fused from Matt Pocock's retro with the kit's /debrief."
disable-model-invocation: true
---

**Fused** from Matt Pocock's `retro` (MIT, plugin 1.3.2) with this kit's
`/debrief`, which now loads this file.

You are improving the agent's **environment**, not the code, so the next session
goes better. Default to the current session unless the user names another.

## 1. Open a working file

Get the date and time. Create `debriefs/YYYYMMDD_HHMM retro.md` in the project
root (create the folder). Every finding and fix goes here as you find it, in
this shape:

```
## Friction point N — <title>

**Problem:** <one sentence>
**Category:** <from step 3>
**Fix — `<file>`:**
<the exact wording to add, replace or remove, ready to apply>
```

A fix states the exact wording, never only a description of the change.

## 2. Read the primary sources

The session itself (or its log), the files it touched, and the steering files:
the project `CLAUDE.md`, `.claude/CLAUDE.md`, the module docs the work read.
Call the Skill tool with `writing-for-agents` before proposing any change to a
steering file.

## 3. Find the friction, in several passes

Make at least two or three passes; each finds what the last missed. Look for
what the user had to correct, rules they had to repeat, misread scope or format,
skipped steps that hurt later, and anything they were frustrated by. Then sort
each into Matt's categories:

- **Navigation**: the agent took long to find something. → a navigation pointer.
- **Automated checks**: a mistake a lint, type check, test or hook could catch,
  or a project with no guardrail at all. Read the project's own check commands
  and CI first; a check that exists but is unwired is the finding.
- **Coding standards**: the reviewer missed it. A **mechanical** rule gets a
  deterministic check, full stop; only a genuine judgement call becomes a
  written standard for `code-review`.
- **Steering files**: an instruction in `CLAUDE.md` that belongs in a standard,
  a check or a folder doc, or a **no-op** that changes nothing.
- **Tool economy**: an expensive tool call that could be cheaper.
- **Information access**: a fact the agent needed and could not reach.

## 4. Place each fix where it belongs

- **This project** (its `CLAUDE.md`, a module doc, a check, a standard): name
  the file.
- **The kit** (a command, skill, the global rules): name the file in the kit's
  SOURCE (`claude-code-kit/` or `claude-code/` in a repo that carries one),
  never in `.claude/`, which is an installed copy overwritten on every install.
- No fixable cause: say so and mark it out of scope.

Keep fixes proportional: a small correction does not justify a rewrite, but say
so when a friction point comes from something structural.

## 5. Present, iterate, then apply only when told

Show the working file, most severe first. Refine it with the user, updating the
file in place. Do not ask for approval and do not apply anything until the user
says to. When they do, apply each fix (kit fixes in its source, then re-run its
installer), and leave the working file in `debriefs/` as the record.
