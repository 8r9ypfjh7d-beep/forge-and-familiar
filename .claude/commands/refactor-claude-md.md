---
description: Generate or refactor the current project's CLAUDE.md (and architecture.md) to the standard format.
---

Generate or update `CLAUDE.md` for the current project.

Read the two reference files: **`project CLAUDE guide.md`** for
section-by-section guidance on what each part should contain, and
**`project CLAUDE example.md`** for a fully worked-out example of the finished
result.

Look for them in `.claude/refs/` inside the project FIRST, then in
`.claude/refs/`. The project-local copy is what a shared `.claude` folder
carries, and a recipient has no `.claude/refs` at all — checking the home
copy first would find nothing and the command would proceed without its own
templates. If neither exists, say so and stop rather than inventing a format.

**Does this project have a PROTECTED tier?** One `ls <project>/spec/`. **No `spec/` folder means no tier** — nothing below applies, and every doc including a `VISION.md`, if the project has one at all, is yours to write normally. Most projects are this case. Where `spec/` DOES sit beside the `CLAUDE.md` you are writing: `CLAUDE.md` and `architecture.md` remain yours — they are the practical tier — but `spec/` and `VISION.md` are not. List them in File Layout and describe them in Documentation Files, and change nothing inside them. Do not restructure the tier to fit this format, and do not "fix" a section of it that reads oddly — there the CODE is the defect when they disagree, and a hook refuses the write. Something in it looks wrong? Append an `OPEN` entry to `spec inbox.md`.

---

## CLAUDE.md Format

A valid project `CLAUDE.md` has exactly these sections in this order, separated by `---`:

```
# Project Instructions
## Coding Guidelines
## File Layout
## Documentation Files
## Known Tasks
```

Rules:
- Never include `General Rules`, `Documentation Management`, `Tiered Documentation Structure`, or `Git Commits` — these belong in the global `.claude/CLAUDE.md` only.
- No placeholder text: remove lines like `[will be added here...]` and any "Entry Format Example:" blocks.
- `## Coding Guidelines` is optional — omit it entirely if there is nothing project-specific to say.
- All other sections are required even if empty (keep the header and `---`).

---

## Steps

**0. Commit current state** — if uncommitted changes exist, `git commit -m "pre CLAUDE.md setup"`. If no git repo, `git init` first.

**1. Scan the project** — list top-level files and folders, one level deeper for significant folders. Identify entry points, source folders, tests, config, build scripts. Check `git log --oneline -20` for recent changes. Read individual files as needed without asking — prefer targeted reads over broad scans.

**2. Find all `.md` files** — note each path and read its first 10–20 lines.

**3. Map docs to code** — for each significant source file or module, note whether a corresponding `.md` doc exists.

**4. Write CLAUDE.md** — if no `CLAUDE.md` exists, generate one from scratch. If one exists, read it, then apply the format rules above, sync File Layout and Documentation Files with the current project state (add new, remove deleted), and show a diff before writing. Confirm with the user before writing.

**5. Ensure `ideas.md` exists** — if the project has no `ideas.md`, create an empty one (`# Ideas\n`). Add it to the `Non-Documentation Files` section in `CLAUDE.md` if not already listed.

**6. Ensure `architecture.md` exists and is current** — required for every project (see the guide's `architecture.md` section for structure and content scope). If missing, create it from the project scan already done in Steps 1–3: intro, `## Component diagram` Mermaid block, then prose per major component. If it exists, check its diagram still matches current components and flag any drift to the user rather than silently rewriting it. Add it as the first entry in the `Documentation Files` section of `CLAUDE.md`.

**7. Report undocumented files** — list files with no corresponding doc, grouped: **High** (core modules, shared utilities) / **Low** (trivial, generated, thin wrappers).
