---
name: triage
description: Sort incoming requests and bugs - ideas.md entries, raw requests, plans waiting on triage - through triage states, check them against VISION and past rejections, grill if needed, and turn ready ones into plan files. Fused from Matt Pocock's triage with the kit's plans/ tracker.
disable-model-invocation: true
---

# Triage

**Fused** from Matt Pocock's `triage` (MIT, plugin 1.3.2) with this kit's
`plans/` tracker. There is no issue tracker: requests live in `ideas.md`, in
what the user brings, and in plan files. Reference docs, Matt's, unchanged:

- [AGENT-BRIEF.md](AGENT-BRIEF.md): how to write a brief an agent can build from.
  Here the brief becomes the body of a plan file, so file paths are allowed
  where the plan's own sections need them.
- [OUT-OF-SCOPE.md](OUT-OF-SCOPE.md): the `.out-of-scope/` record of rejected
  requests. Read its `#42` references as plan or `ideas.md` entry names.

Triage is for requests nobody has decided on. A plan `/new-plan` or `to-tickets`
wrote is already decided: never triage it.

## Roles

Recorded as lines at the top of the plan file, under its title:

- `Category: bug` or `Category: enhancement`
- `Status: needs-triage` | `needs-info` | `ready-for-agent` | `ready-for-human` | `wontfix`

One of each per plan. Never write `DEFECTS` in a triage status: that word
belongs to the code-defect plans the project's gate counts. A new request goes
to `needs-triage` first; from there to any other state; `needs-info` comes back
to `needs-triage` when the answer arrives. The user can override any time; ask
before a transition that looks unusual.

## Show what needs attention

Oldest first, three buckets, a count and one line each:

1. **Untriaged**: `ideas.md` entries with no plan yet, and anything the user
   has just brought.
2. **`Status: needs-triage`** plans.
3. **`Status: needs-info`** plans whose missing answer has since arrived.

Let the user pick.

## Triage one request

1. **Gather context.** Read the request and any earlier triage notes. Read the
   code through the project's map and folder docs, the `GLOSSARY.md` and ADRs if
   present. Two checks: **already built?** (search by domain idea, not the
   request's words, and say where you looked); **rejected before?** (read
   `.out-of-scope/*.md` and `VISION.md`'s Non-Goals: a non-goal that covers it
   is a strong `wontfix` signal; quote the line).
2. **Recommend** a category and state, with reasons and a short code summary.
   Wait for the user.
3. **Verify the claim.** A bug: reproduce it from the steps given (the
   `diagnosing-bugs` feedback loop, if it resists). Report confirmed (with the
   code path), failed, or not enough detail.
4. **Grill if needed.** Call the Skill tool with `grilling` and `domain-modeling`
   and sharpen it a round of questions at a time, updating `GLOSSARY.md`/ADRs
   as decisions land.
5. **Apply the outcome**, in a plan file named as `/new-plan` names them
   (`plans/YYYYMMDD_HHMM <name>.md`); move an `ideas.md` entry into it and leave
   a one-line pointer where it was:
   - `ready-for-agent`: the plan's body is an agent brief (AGENT-BRIEF.md) plus
     the plan sections `/execute` reads (Tests, Documentation Changes). Then
     `/roadmap` if its order matters; `implement` builds it.
   - `ready-for-human`: the same, plus why it cannot be delegated (a judgement
     call, outside access, hands-on testing).
   - `needs-info`: the triage notes below, naming who must answer.
   - `wontfix`, by reason: **already built** → say where it lives, no
     out-of-scope record; **rejected bug** → a short reason; **rejected
     enhancement** → write or extend `.out-of-scope/<concept>.md`, and if it is a
     standing direction call, offer to add it to `VISION.md`'s Non-Goals with
     `/vision`.

Triage notes in a plan file start with `> Triaged by AI, <date>.`

```markdown
## Triage Notes

**What we've established so far:**
- point 1

**What we still need (from <who>):**
- question 1
```

Put everything settled while grilling under "established" so it is not lost.
Questions are specific and answerable, never "please give more info".

## Quick override

"Move <plan> to ready-for-agent": trust the user, say what you will change, do
it, skip the grilling, and ask whether they want an agent brief written.

## Resuming

If triage notes exist, read them, check what has been answered, and show the
updated picture before going on. Never re-ask a settled question.
