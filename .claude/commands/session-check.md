---
description: Is this session old or live? Old - merge what master lacks, write down what is left, verdict safe to delete. Live - check it is in sync, verdict continue
---

The owner is deciding what to do with THIS session: delete it (with its
conversation and its branch, if not master), or keep working in it. It may be an
old session that master has long since moved past, or a live one mid-task.
Find out which, and make sure neither choice loses work.

**You delete nothing yourself** — not the branch, not files, not the worktree.
You merge, sync, and write things down; then you give a verdict. The owner
deletes.

---

## 1. Read the state

```bash
git branch --show-current
git status --porcelain
git fetch origin
git log --oneline origin/master..HEAD     # commits only on this branch
git log --oneline HEAD..origin/master     # commits master has that we lack
git diff origin/master...HEAD --stat      # what this branch changed since forking
git log -1 --format=%cr HEAD              # last activity
```

Work out which uncommitted files are THIS session's (from the conversation and
the branch's own changes). Other sessions' files are not yours — see
*Concurrent Agents*.

## 2. Classify: old or live

**Old** if any of these hold:
- the session's plan is in `plans/done/`, or its `ROADMAP.md` row is done
- master has rewritten or superseded the code this session was working on
- the work was abandoned, or nothing happened on it for a long time

**Live** if its plan is still open, the work is mid-task, and master has not
overtaken it. When unsure, ask the owner — one question, not a guess.

## 3a. Old session — retire it

Sort every change on this branch:

- **already on master** (same change, or a newer version of it) — skip
- **superseded** (master rewrote or removed that area on purpose) — skip, name it
- **missing from master and still useful** — merge it
- **half-finished or broken** — do not merge; record it (step 4)

Merge with `git merge` or `cherry-pick` — never `checkout`/`restore` this
branch's files over master's. **Never delete new code: on conflict, master's
newer code wins unless this branch's version is clearly the fix.** Unsure → ask.
Run the project's tests after the merge, then commit and push.

## 3b. Live session — check it can continue

Do NOT merge unfinished work into master. Instead check:

- **behind master?** If `HEAD..origin/master` has commits, merge master INTO
  this branch and run the tests. Conflicts → report them, don't force them.
- **plan still current?** Its plan file exists, is not in `plans/done/`, and
  nothing on master already did the same work.
- **committed?** Uncommitted session work that is complete → commit it.

## 4. Write down what is left

Any unfinished work — open edges on merged code, skipped half-done changes,
ideas from the conversation — must be in the project's `ROADMAP.md` or a
`plans/` file. Check what is already there; add what is missing **in this
turn** (see *Write it down in the turn you say you will*). For a live session
this is the plan it continues from; for an old one it is the only record left.

## 5. Report

1. **Verdict**, one of:
   - `CONTINUE` — live, in sync with master, plan current
   - `SAFE TO DELETE` — old, everything useful merged and pushed, the rest written down
   - `NOT YET` — something blocks both; say exactly what
2. **Why old / why live** — the evidence from step 2.
3. **Merged / synced** — what moved, with commit hashes.
4. **Skipped** — already on master, or superseded.
5. **Left to do** — each item and where it is now recorded.
