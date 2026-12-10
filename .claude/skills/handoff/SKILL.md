---
name: handoff
description: "Hand the work to a fresh session or another machine as one copyable prompt - the goal, where it stands, known failures, what is unverified. Fused from Matt Pocock's handoff with the kit's /next-prompt."
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

**Fused** from Matt Pocock's `handoff` (MIT, plugin 1.3.2) with this kit's
`/next-prompt`, which now loads this file.

Write a prompt for a reader with none of this conversation: after a `/clear`,
in a new session, or on another machine (the Mac, the PC, a cloud session). If
the user said what the next session is for, aim the prompt at that.

## What it covers

Include what applies, skip what does not:

1. **When it was written**, date and time, and that every claim was true then
   but may have moved: check branches, the tree and plan status before acting.
2. **The goal**, in a sentence or two, and the project folder.
3. **Where it stands**: done, in progress, the plan file and stage. If
   `plans/.roadmap-state.md` exists, point at it rather than repeating it.
4. **What to look at first**: the files or commands that orient fastest.
5. **Known failures, and why.** One sentence each, so nobody spends an hour
   rediscovering them.
6. **What passes while still broken**: a check that is green over a known
   breakage, or the next reader reports success and everyone believes it.
7. **What is unverified**, including what cannot be checked on the next machine.
8. **Suggested skills and commands** for the next session (`/continue-roadmap`,
   `/execute`, `diagnosing-bugs`…).
9. **What you want back**, if anything.

## Rules for the prompt

- **Context, not orders.** The next agent is capable: hand over the goal and
  what is known; do not script its steps or give branch orders unless asked.
- **Point, do not copy.** Plans, ADRs, commits and docs are named by path, never
  pasted in.
- **Self-contained.** Repo-relative paths, commands runnable as written, no
  "as we discussed".
- **Redact** keys, passwords and personal data.

## Where it goes

Show it as ONE fenced code block the user can copy whole; prose for the user
stays outside the block. Then save it:

- **Same machine, fresh session** (the usual case after `/clear`): the OS temp
  folder (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows), not the project.
- **Another machine or a cloud session**: ask, then write `next-prompt.md` in
  the project folder (overwrite an older one), commit and push it, and print one
  copyable line: ``Continue this work: read `<path to next-prompt.md>` ``.

Close with one or two lines outside the block on what you were unsure of: that
is where a wrong assumption gets caught.
