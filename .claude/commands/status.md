---
description: Where does this project actually stand - branch, tree, gate, queue, and what is left - read from files, never from memory
---

Answer "where are we / what is left" from FILES, not from what you remember.

**This exists because the answer is mechanical and the memory is not.** An agent
deep in a session will answer from what it has been doing, which is the part of
the truth it happens to hold. Everything below is a command whose output the
user can check.

Run it when asked "what is left", "what is the status", "did you push", "what is
still open" — or at the start of a session before proposing anything.

---

## Read these, in order

```bash
git branch --show-current
git status --porcelain          # empty = clean
git log --oneline -5
git log --oneline origin/master..HEAD | wc -l   # commits not on master
```

Then, if the project has them:

- its **gate** (`verify.sh` or whatever `CLAUDE.md`'s Known Tasks names) — for
  open architect questions, unfixed code defects, and the gates this machine
  cannot run
- `ROADMAP.md`'s `## Queue` — the phase, and what is `next`
- `plans/.roadmap-state.md` — what is in flight, and what the owner said
- `plans/` — plans not in `done/`

**Do not run a full test suite for a status question.** It takes minutes and
answers a different question. Report the gate's last known result and say when
it ran; if that is unknown, say so rather than guessing or running it.

---

## Report

Short. A table or a few lines, not an essay:

- **Branch**, whether the tree is clean, and whether anything is unpushed or
  unmerged.
- **Where the roadmap is** — phase, and what is next.
- **What is open**: architect questions, unfixed defects, blocked stages, and
  what each is blocked on.
- **What is left**, split by WHERE it can be done — this machine, another
  machine, or waiting on a person. That split is usually the actual answer:
  "what is left" and "what is left *here*" are different questions and the user
  generally means the second.
- **Anything you cannot account for**: uncommitted files no plan explains, a
  branch nobody named, a stage marked done whose acceptance criterion has no
  test.

## Two things to be strict about

**Say what has NOT been verified, not only what passed.** A gate that skips
Flutter and Docker has not passed those; a stage green on one machine is not
green. Every status report that omits this reads as more finished than it is,
and that is the direction the omission always goes.

**Never report a subagent's claim as a result.** If a worker said the suite
passed, the status is "a worker reported PASS at <time>", not "the suite
passes" — unless you ran it. That distinction caught a real false PASS on the
run this command was written during: a worker reported the gate green when its
race suite had failed.
