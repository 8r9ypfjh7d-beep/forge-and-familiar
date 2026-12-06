---
description: Write a copyable prompt handing work to a fresh session or another machine - the goal, where things stand, what to expect - optionally saved to a file
---

Write the prompt the user will paste into a **fresh session** — after a chat
clear on this machine, or on another machine (the laptop with Docker and
Flutter, the VPS, a second PC). It is written for a reader with none of this
conversation.

Output ONE fenced code block the user can copy whole. Prose around it is for
the user, never inside it.

**Hand over context, not orders.** The next agent is capable and will use its
own judgement. Tell it what the goal is and what you know; do not script its
every step or fill the prompt with prohibitions. No branch instructions unless
the user asked for them.

---

## What the prompt should cover

Include what applies; skip what does not.

1. **The goal.** What the work is for, in a sentence or two, and the project
   folder it lives in.
2. **Where it stands.** What is done, what is in progress, the plan file if
   there is one.
3. **What to look at first** — the files or commands that orient a newcomer
   fastest.
4. **Known failures, and why.** If you already know why something fails, say
   so in one sentence, so they do not spend an hour rediscovering it.
5. **What passes while still broken.** A check that goes green over a known
   breakage must be called out, or the reader reports success and everyone
   believes it.
6. **What is unverified**, including what cannot be checked on their machine,
   so a pass is not read as more than it is.
7. **What you want back**, if anything — be specific.

---

## Rules for the prompt itself

- **Self-contained.** Paths absolute or repo-relative, commands runnable as
  written. No "as we discussed".
- **Facts, not a narrative.** Link the plan for the story.
- **Short.** Context and goal over checklists of don'ts.

---

## Save to a file?

After showing the prompt, **ask the user whether to save it to a file** —
useful when the prompt is long, or when they will clear the chat and resume
here.

If yes: write it to `next-prompt.md` in the current project's folder
(overwrite an older one), then print a one-line copyable prompt pointing at it:

```
Continue this work: read `<path to next-prompt.md>`
```

Then, outside the block, tell the user in one or two lines what the prompt
asks for and anything you were unsure about — that is where a wrong assumption
gets caught.
