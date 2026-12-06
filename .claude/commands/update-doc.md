---
description: Update the project's docs and CLAUDE.md to reflect the code changes made in this session.
---

Update documentation and code organization to reflect recent changes made in this session.

---

## Steps

**1. Confirm recent changes** — run `git log --oneline -5` and `git diff HEAD~5..HEAD` to see what changed. Skip if the session was short and it's already clear.

**2. Read project `CLAUDE.md`** — read the File Layout and Documentation Files sections to understand the existing module structure and the authoritative mapping of source files to doc files. Use this as context for all steps below.

**2b. Does this project have a PROTECTED tier?** One `ls <project>/spec/`. **No
`spec/` folder means no tier at all** — nothing here applies, every doc is
ordinary, and a `VISION.md` (if the project even has one) is yours to update
like any other file. Most projects are this case.

Where `spec/` DOES sit beside the project's `CLAUDE.md`, that folder and
`VISION.md` are OUT OF SCOPE for every step below — do not update them, and do
not propose edits to them. Read that `CLAUDE.md` for which documents it calls
theoretical; the membership is the project's to declare, not a fixed list. Why
it matters: there the CODE is the defect when they disagree, so this command's
whole premise — *make the doc match what was built* — is backwards, and
following it would silently delete a requirement nobody has built yet. A hook
refuses the write anyway; the reasoning is the part you have to stop. Found the
tier stale or wrong? Append an `OPEN` entry to `spec inbox.md`.

**3. Refactor new logic into dedicated files** — for each changed source file, read it and assess whether any newly added code is a self-contained logic component that belongs in its own file. If so, move it — ask the user for confirmation before doing so.

**4. Update or create documentation** — for each changed or new source file, check if a corresponding `.md` doc exists. If it does, update it. If it doesn't and the file is non-trivial, create one. Ensure every doc has a `## Optimizations and Features` section (create it, even empty, if missing). Check whether recent changes introduced a notable optimization or feature not yet recorded there — if so, add an entry.

**5. Update `CLAUDE.md`** — update the File Layout and Documentation Files sections to reflect any new files, moved code, or new docs. Also scan the Known Tasks section for file paths that the recent changes may have invalidated (moved files, renamed folders) — update any stale paths. Do not touch other sections.

**6. Update `architecture.md`'s diagram** — if `architecture.md` exists and recent changes added, removed, or renamed a component shown in its diagram (or changed a boundary-defining signature shown on it), update the `## Component diagram` Mermaid block and the matching prose section. Wording tweaks inside a single module's own doc, or internal signature changes that don't cross a component boundary, do not require an update here.
