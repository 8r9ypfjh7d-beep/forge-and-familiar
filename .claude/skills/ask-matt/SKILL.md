---
name: ask-matt
description: Ask which command or skill fits your situation - one router over the kit's commands and Matt Pocock's skills. Fused from Matt Pocock's ask-matt with the kit.
disable-model-invocation: true
---

# Ask Matt

**Fused** from Matt Pocock's `ask-matt` (MIT, plugin 1.3.2): one map over this
kit's slash commands and Matt's skills, fused or copied. Nobody remembers them
all, so ask.

Before saying what a command or skill does, or that a step can be skipped, read
its file (`.claude/commands/<name>.md` or `.claude/skills/<name>/SKILL.md`). The
lines below are for orientation only.

## The main flow: idea → shipped

1. **Not decided yet?** `/add-idea` puts it in `ideas.md`, the one place that is
   not a commitment.
2. **Sharpen it.** `grill-with-docs` in a repo (it keeps `GLOSSARY.md` and ADRs),
   `grill-me` with no repo. `/new-plan` opens with the grilling itself.
3. **A question only running code can answer?** Detour: `handoff` out,
   `prototype` in a fresh session, `handoff` back.
4. **Write it down as a plan.** `/new-plan` (or `to-spec` after a long grilling)
   writes `plans/YYYYMMDD_HHMM <name>.md`; `to-tickets` adds `## Stages` with
   `Blocked by:` lines. `/continue-plan` picks a plan back up.
5. **Order matters?** `/roadmap` puts the plan in the queue. A "should we do
   X?" question is `/vision`'s: `/execute` stops without a `VISION.md`.
6. **Build it.** `implement <plan>` (`/execute` + `tdd` + `code-review`). A
   roadmap row always goes through `/execute roadmap`. `/execute-orchestration`
   forces the worker lane when you want a checker who is not the author.
7. **Going up as a PR?** `pr` writes the body.
8. **Close the loop.** `retro` (or `/debrief`) after a build, above all one that
   went sideways: it fixes the environment, not the code.

Keep steps 2–4 in one unbroken session so the grilling, plan and stages share
the same thinking; each build can start fresh from the plan.

## On-ramps

- **Requests and bugs piling up** (`ideas.md`, things people asked for) →
  `triage`. Not for plans already written: those are decided.
- **Something is broken** → `diagnosing-bugs`, then `retro` in the same session.
  Where the finding is that no test seam can lock it down,
  `improve-codebase-architecture`.
- **Huge and foggy, too big for one session** → `wayfinder`. It produces
  decisions, not code, and hands off at `to-spec`. Never for a well-scoped
  feature.

## Sessions

- `/status`: where the project stands, read from files.
- `/continue-roadmap`: pick up work a previous session left.
- `handoff` (or `/next-prompt`): a prompt for a fresh session or another machine.
- `/session-check`: before deleting a session, or to decide whether to keep it.
- At a phase boundary — continue, `/clear`, `handoff`, a subagent or `/compact`:
  see [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md).

## Codebase and docs health

- `improve-codebase-architecture` about weekly; pick a candidate and take it to
  `/new-plan`. `codebase-design` is the bench for designing the chosen module.
- `/update-doc` after code changes; `/consice-doc` when docs feel heavy;
  `/refactor-claude-md` for a project `CLAUDE.md` out of format.
- `/rename-across` for a rename that spans code and docs.

## Vocabulary underneath

- `domain-modeling`: the project's words, `GLOSSARY.md`, ADRs.
- `codebase-design`: module, interface, depth, seam, adapter.

## Standalone

- `research`: a background agent reads primary sources and leaves a cited file.
- `to-questionnaire`: the answer is in someone else's head; write them questions.
- `wizard`: a bash script that walks a human through steps only they can do.
- `wait-what` (or `/explain-100-words`): that did not land, say it simpler.
- `teach`: learn a topic over several sessions.
- `writing-for-agents`: how to write skills, `CLAUDE.md` and docs agents read.

## Only when you ask for them

- `/protect-spec` and `/architect`: a locked `spec/` folder with an architect.
  Most projects should not have one.
- `/commit-sweep`: needs the original `prog/` folder layout.
- `setup-matt-pocock-skills`: not needed; `.claude/CLAUDE.md` → Agent skills
  already configures the tracker.
