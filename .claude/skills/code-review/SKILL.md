---
name: code-review
description: "Review the changes since a fixed point along two axes, Standards (the project's and the kit's rules) and Spec (the plan file), in two parallel sub-agents reported side by side. Fused from Matt Pocock's code-review with the kit's /execute reviewer rules. Use to review a branch, a stage, work in progress, or when asked to review since X."
---

**Fused** from Matt Pocock's `code-review` (MIT, plugin 1.3.2) with the review
rules of this kit's `/execute` (I4, I5, O5). `/execute` and `implement` run it as
their reviewer.

Two-axis review of the changes since a fixed point:

- **Standards**: does the code follow this project's documented rules?
- **Spec**: does the code do what its plan asked for, and only that?

Both axes run as **parallel sub-agents**, each started with a fresh context
window, so they do not pollute each other; this skill then puts their findings
side by side. **Findings only, never the diff back.**

## 1. Pin the fixed point

Whatever the caller named (a commit, branch, tag, `main`, `HEAD~5`). If nothing
was named, ask. The diff is `git diff --merge-base <fixed-point>` plus untracked
files (`git ls-files --others --exclude-standard`); the commits are
`git log <fixed-point>..HEAD --oneline`. Confirm the ref resolves and the diff
is not empty before spawning anything.

## 2. Find the spec

In this order:

1. The plan the caller passed (`implement` and `/execute` always pass it).
2. The plan the branch or commits came from: a `phase/<plan>` branch, or a plan
   in `plans/` or `plans/done/` whose stages match the commits.
3. The `ROADMAP.md` queue row that names a plan.
4. Ask. If there is no spec, the Spec sub-agent is skipped and the report says
   "no spec available".

## 3. Find the standards

Every file that says how code here must be written:

- the project `CLAUDE.md` (its Coding Guidelines and rules) and `.claude/CLAUDE.md`;
- the module doc of every folder the diff touches, **including its
  `## Optimizations and Features`**: deleting or bypassing something recorded
  there is a finding;
- `VISION.md`'s Hard Constraints;
- `CODING_STANDARDS.md` or `CONTRIBUTING.md` if present.

On top of those, the Standards axis carries the **smell baseline**: Fowler's
code smells (_Refactoring_, ch. 3). A documented project rule always wins over
it, and every smell is a labelled judgement call ("possible Feature Envy"),
never a hard violation. Skip anything tooling already enforces. Each reads
*what it is* → *how to fix*:

- **Mysterious Name**: a name that does not say what it does or holds. → rename; if no honest name comes, the design is murky.
- **Duplicated Code**: the same logic shape in more than one hunk or file. → extract it, call it from both.
- **Feature Envy**: a method reaching into another object's data more than its own. → move it to the data.
- **Data Clumps**: the same few fields or params travelling together. → bundle them into one type.
- **Primitive Obsession**: a primitive standing in for a domain concept. → give the concept a small type.
- **Repeated Switches**: the same switch or if-cascade on the same type in several places. → polymorphism, or one shared map.
- **Shotgun Surgery**: one logical change forcing scattered edits. → gather what changes together.
- **Divergent Change**: one module edited for several unrelated reasons. → split it.
- **Speculative Generality**: abstraction or parameters the plan does not need. → delete; inline until a real need shows.
- **Message Chains**: long `a.b().c().d()` walks the caller should not depend on. → hide the walk behind one method.
- **Middle Man**: something that mostly just delegates. → call the real target directly.
- **Refused Bequest**: an implementer ignoring most of what it inherits. → composition instead.

## 4. Spawn both sub-agents together

Pass `model` on both (the global rules' review model; never Haiku, and never
below Opus for security or money). Run them in the foreground and collect both.

**Standards prompt:** both diff commands and the commit list; the standards
files from step 3; the smell baseline pasted in full. Brief: *"Report, per file
or hunk, (a) each place the diff breaks a documented rule, citing file and rule,
and (b) any baseline smell, named, with the hunk quoted. Mark documented-rule
breaches as hard and smells as judgement calls. Skip what tooling enforces.
Under 400 words."*

**Spec prompt:** both diff commands and the commit list; the plan file's path.
Brief: *"Report (a) what the plan asked for that is missing or partial;
(b) behaviour the plan did not ask for (scope creep); (c) what looks implemented
but wrong; (d) for each acceptance criterion, the test that covers it, by name,
or `NO TEST` (a renamed test is not coverage); (e) anything a comment, doc line
or test name CLAIMS that the code does not do. Quote the plan line for each.
Under 400 words."*

## 5. Report

The two reports under `## Standards` and `## Spec`, verbatim or lightly
cleaned. **Do not merge or rerank them**: code can follow every rule and build
the wrong thing, or build the right thing against the rules, and one axis must
not hide the other. End with one line: findings per axis and the worst within
each.

Where the change touches authentication, authorization, grants, crypto or a
network transport, say so first: `/execute` holds the commit until these
findings are dealt with.
