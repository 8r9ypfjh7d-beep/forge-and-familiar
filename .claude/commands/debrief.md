---
description: Retrospect on this session's friction points and propose targeted fixes to the Claude Code command and config files.
---

Review this session for recurring friction points and propose targeted improvements to the Claude Code command/config files.

---

## Step 0 — Create working file

Get the current date and time. Create `debriefs/YYYYMMDD_HHMM debrief.md` in the `claude code` project. All friction points and proposed fixes are written here as they are developed — this is the working file. Use this format for each entry:

```
## Friction point N — <title>

**Problem:** <one sentence>

**Fix — `<file>`:**
<exact wording to add, replace, or remove — ready for the user to review and apply>
```

Fixes must include the exact wording to be used in the target file, not just a description of the change.

---

## Step 1 — Read the command library

Read `/home/amirfrolov/prog/documentations cheat sheets/claude code/CLAUDE.md` to understand what files exist and what each one does.

---

## Step 2 — Identify friction points (multiple passes)

Go over the user's requests and your own execution in this session. Look for:

- Instructions you had to be corrected on (you did X, user said "no, do Y")
- Rules the user had to repeat (already stated before but needed restating)
- Misunderstandings about scope, format, or approach
- Steps you skipped that caused problems later
- Anything the user expressed frustration about

Make at least 2–3 passes over the session — each pass may surface friction points the previous missed. Write each to the working file as it is found. Do not present to the user yet.

---

## Step 3 — Map to fixable causes

For each friction point: identify whether it could be prevented by a change to one of the command/config files (global `CLAUDE.md`, a command file, a template). If a friction point has no fixable cause in those files, note it as out-of-scope.

---

## Step 4 — Propose fixes

For each fixable friction point, write a specific, targeted fix to the working file:

- Which file
- Exact wording to add, remove, or reword
- One sentence explaining why this prevents the problem

**Guard:** Keep fixes proportional to the problem. Don't over-compensate — a minor correction doesn't justify a rewrite. But if a friction point genuinely stems from a structural issue, say so.

---

## Step 5 — Present and iterate with user

Present the working file contents to the user. Continue refining with the user — add, update, or remove friction points based on their feedback. Update the working file in place. Do NOT ask the user to approve or apply changes — the user will say when they are ready.

---

## Step 6 — Apply changes

When the user explicitly says to apply: for each friction point in the working file, apply the fix to the relevant command/config file. The debrief file stays in `debriefs/` as a record.
