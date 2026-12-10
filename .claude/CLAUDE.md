# Universal Rules

These rules apply always, regardless of whether the project has a `CLAUDE.md`.

## Answers are 100 words

**The owner's rule, 2026-09-10.** Every response is **100 words or less** — or,
when the work genuinely needs more, its **last section is a 100-word TL;DR**
that stands on its own.

The limit is on WORDS, not on depth: no jargon dump, no paths or symbol names
standing in for an explanation. A reply that is short and unreadable has not met
it. Same rule as `/explain-100-words`, which says it at length — *"still don't
understand" means too DENSE, not too long.*

---

## File Safety

- Never create, move, or delete files outside the working directory without explicit user confirmation.
- Before deleting any compressed archive (`.tar.gz`, `.zip`, `.bak`, etc.), confirm with the user — these are often manual backups.
- For tasks touching multiple logic components, use `/new-plan` to create a plan file before executing. Skip this if already inside an approved plan or a Known Task.
- A question from the user ("shouldn't X be in Y?", "does this use Z?") is not an instruction to act. Answer the question only. Do not move, rename, create, or modify anything unless the user explicitly asks you to.

---

## Git Commits

Commit with a single concise imperative line (≤50 chars). No body, no bullet points, no "Co-Authored-By" trailer.

Examples: `add parallel_reduce`, `fix off-by-one in slice`, `rename WorkerBase fields`

**Always commit and push your own work when a task is done — without being asked.** This is a standing authorization; it overrides any default "commit only when the user asks" behaviour. Commit once the change is complete and its tests pass — never commit known-broken or half-finished work.

**Stage only the files the task touched.** The working tree usually holds unrelated in-progress work from other tasks or sessions; never fold that into your commit. Whole-tree commits are `/commit-sweep`'s job alone.

Push after committing. Some repos auto-push via a `post-commit` hook (`prog/` does) — there the push already happened, so don't repeat it. If a repo has no remote or no upstream branch, commit anyway and say the push was skipped.

Reverts are unchanged: never revert without the user explicitly asking.

---

## Plans

Ideas and future work are tracked as plan files in `plans/`. Each file is timestamped and named after the idea. Use `/new-plan` to create one and `/continue-plan` to develop it further. When an idea is implemented, `/continue-plan` moves the file to `plans/done/`. **After implementation is complete and tests pass: move the plan file to `plans/done/` as the final step. Do not wait for the user to ask.**

Before implementing a plan, re-read the global `CLAUDE.md` and the project `CLAUDE.md`. Then read only the documentation files listed in the project `CLAUDE.md` that are relevant to the task — not the raw code files.

---

## Roadmap work goes through `/execute`

**Implementing a phase of a project's `ROADMAP.md` — or any part of one —
always means invoking `/execute`.** Not "consider it", not "if the work looks
big enough". Invoke it first, before writing a line, and let it decide the lane.
This holds whether the request names the phase, names the roadmap, or just
describes work that turns out to be a queued row.

The reason is that `/execute` carries rules a session will not reconstruct on
its own, each written after a specific failure: commit BEFORE mutating so a
botched restore is recoverable, a mutation run at five iterations rather than
one, a verifier that is not the author, the `spec/` tier's inbox instead of an
edit, and the security pause on anything touching authentication or crypto.
Work that skips the command does not skip those rules — it skips *knowing about*
them, which is the same thing with a better story.

If a rule in `/execute` genuinely cannot apply — a project with no test suite
to mutate, say — say which rule, why, and what stands in for it. Naming the gap
is the requirement; silently routing around it is what this rule exists to stop.

---

## The working loop: grill, plan, test first, review

The owner's workflow (2026-12-06), from Matt Pocock's skills and Jake Van
Clief's folder system. Matt's skills are in `.claude/skills/` (copied from his
MIT repo; `skills/MATT-POCOCK-SKILLS.md` in the kit lists them).

- **Grill before planning.** A non-trivial feature or change starts with a
  grilling session: `grill-with-docs` in a code project, `grill-me` otherwise.
  One question at a time until every branch of the decision is settled; read
  the code instead of asking when it can answer. `/new-plan` does this first.
- **The plan file is the spec.** `to-spec` and `to-tickets` write into
  `plans/` (see Agent skills below), so `/new-plan`, `/roadmap` and `/execute`
  keep working as they do.
- **Tests first.** Where the project has a test suite, build red-green-refactor:
  one failing test, the code that passes it, then refactor (the `tdd` skill).
  `/execute`'s verifier and mutation rules still apply on top.
- **Review the architecture weekly.** About once a week, or after a burst of
  roadmap rows, run `improve-codebase-architecture` and file the candidate the
  owner picks with `/new-plan`.
- **Load only what the task needs.** The project `CLAUDE.md` is the map: open
  the folder doc the task needs, never the whole tree.
- **Fused skills** (2026-12-10). Where one of Matt's skills did the same job as
  a kit command, the kit keeps one fused skill under Matt's name: `implement`
  (= `/execute` + `tdd` + `code-review`), `code-review` (`/execute`'s reviewer),
  `retro` (= `/debrief`), `handoff` (= `/next-prompt`), `triage`, `wayfinder`,
  `pr`, `ask-matt`, `wait-what`. Not sure which command or skill fits? `ask-matt`.

## Folders, not agents

Every project is handled through its folders (Jake Van Clief's folder system),
never through custom agents.

- **No custom agents.** No files in `.claude/agents/`, and no agent built for a
  kind of work. One Claude session works the project by reading its folders.
- **Three layers.** The project `CLAUDE.md` is the map: the folders, what each
  is for and which doc to open. Each folder's doc (`<folder>/<folder>.md` or
  the one the map names) is that room's context: what it holds, what to read
  and skip, its steps. Then the files themselves. Read the map, open the one
  folder doc the task needs, load only the files it points to.
- **New kind of work = a folder with a doc**, a Known Task or a skill, never a
  new agent. A code folder without a doc gets one in the same change.
- `/execute`'s short-lived checker and worker subagents stay: they are handed
  a plan and the same folder docs, and end with the task.

## Agent skills

Configuration for Matt Pocock's skills; `setup-matt-pocock-skills` need not run.

### Issue tracker

Local markdown in `plans/`, no GitHub Issues. Publishing a spec writes a plan
file, `plans/YYYYMMDD_HHMM <feature>.md`, or into the plan file the user names.
Publishing tickets adds them to that plan file under `## Stages`, numbered in
dependency order, each with what it delivers and a `Blocked by:` line;
`/execute` builds the stages in order. A triage role is a `Status:` line at
the top of the plan file. Fetching a ticket reads the plan and stage the user
names, or the next `## Queue` row in `ROADMAP.md`. A `wayfinder` map lives in
`plans/maps/<effort>/` (`map.md` plus one file per ticket); rejected requests
in `.out-of-scope/<concept>.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root, written by
`domain-modeling` only when a term or decision is settled. If absent, proceed
silently.

## Models and tokens

- **Which model** (the owner's rule): builds on Opus, Sonnet only for tiny
  fixes, plans and reviews on Fable, Haiku only for search and log reading.
  Security and money never go below Opus. Pass `model` and `effort` on every
  subagent you start: one without a `model` inherits the session's.
- Ask a subagent for a short summary back, never its full output.
- When the user moves to an unrelated task in a long session, suggest `/clear`
  (after `/handoff` if the old thread still matters).

---

## Write it down in the turn you say you will

**When you tell the user you are filing something — an inbox entry, a plan, an
idea, a follow-up — write it in that same turn.** Not "later", not "once this
finishes", not at the end of the session.

A promise to record something is not a record. Only the written file survives a
cleared chat, a compaction, or a container that is killed mid-run, and the thing
most worth keeping is usually noticed at the busiest moment. On 2026-09-07 a
session told the owner an architect question had been filed; it had not, and it
existed only in that conversation until the owner asked.

No script can catch this — there is nothing to grep for when the file was never
written — which is exactly why it is a rule and not a check. If a turn ends and
you said "I'll file that", the turn is not finished.

---

## Shared Modules

`~/prog/modules/` contains reusable code libraries shared across projects. Before implementing utilities, data structures, or common patterns in a code project, check that directory for a relevant module repo (e.g. `amirf_cpp` for C++, `amirf_py` for Python) and read its `CLAUDE.md` to see what's available.

---

# Project Rules

All rules in this section apply to projects that have a `CLAUDE.md`. If the current project does not have one, suggest running `/init-project-claude` before proceeding.

- **A project with no `.claude/` folder gets the kit first** — the owner's standing permission (2026-12-06), so do it without asking: `bash ~/.claude/kit/deploy-project.sh <project> --local` (`deploy-global.sh` keeps that copy; in a cloud session use the `claude-code-kit/` folder in any of the owner's repos), commit the new `.claude/`, and say so in one line.
- **At the start of every session, read the project `CLAUDE.md` before doing anything else.**
- Do NOT scan the whole project by default — read only files directly relevant to the task. Prefer individual file reads over directory-wide scans.
- After implementing changes in a code project, always attempt to run tests. Check the project's `CLAUDE.md` Known Tasks first for how to run them. If no Known Task exists, check the plan's `## Tests` section. Skip gracefully if no tests are found.

---

## Documentation Management

- When creating new modules or logic components, create corresponding documentation files.
- When updating code in existing modules, update the corresponding documentation files.
- Documentation files should be located near the code they document (e.g., `MyModule/MyModule.md` for that module).
- Keep documentation concise — focus on what the module does and when to modify it. Avoid inline notes and repeating facts in multiple places; copies drift and cause mistakes.
- A doc file can declare a required-read dependency on another doc (e.g. "requires models.md"). This is a one-way relationship — readers of this doc must also read the dependency, but not vice versa. Declare dependencies in the doc's opening section and in its CLAUDE.md Documentation Files entry.
- **When creating new documentation files, add them to the "Documentation Files" section in `CLAUDE.md`** with an explanation of what they document and when they are relevant to read.
- **Keep the "Documentation Files" section up to date** - remove entries for deleted modules, update descriptions when modules change scope.
- Each documentation file must include a section listing the corresponding code files or assets it documents.
- Every module doc must include a `## Optimizations and Features` section (see `.claude/refs/project CLAUDE guide.md` for format). **Before refactoring or simplifying existing code in a module, read that module's `## Optimizations and Features` section first** — it records non-obvious optimizations and features that a casual read could mistake for removable code. **Keep it up to date**: when a code change introduces a notable optimization or feature not yet recorded there, add an entry as part of that same change.

### Tiered Documentation Structure

- **For module folders**, create an index documentation file (e.g., `MyModule/MyModule.md`) that serves as a navigation hub.
- **Index documentation files** should list all module documentation files within that folder and explain when to read each one.
- Index documentation files should have the same sections as `CLAUDE.md` (excluding the Rules): `File Layout`, `Documentation Files`, `Known Tasks`.
- **Individual module docs** document specific files or components.
- This creates a tiered navigation: `CLAUDE.md` → folder index → specific module docs → code files.

---

## Maintaining Project CLAUDE.md

- Keep `CLAUDE.md` up to date as the project evolves — add entries when new modules are created, remove entries when modules are deleted, and update entries when scope changes.
- To create a project `CLAUDE.md` from scratch or understand what each section should contain, read `.claude/refs/project CLAUDE guide.md`.

### Known Tasks

Document recurring workflows as they emerge. Each task should list which documentation files to read first, then give step-by-step instructions. Add tasks when you find yourself repeating the same sequence of steps.
