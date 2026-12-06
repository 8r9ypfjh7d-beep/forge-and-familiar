---
description: Commit every project under prog/ one at a time, then the top-level repo — a full-tree sweep after mixed work.
---

Walk every project under `prog/`, commit each one individually, and leave the top-level repo fully committed. This is the one command that commits work it did not itself do — everywhere else the rule is to stage only what the current task touched (see *Git Commits* in the global `CLAUDE.md`). The top-level repo auto-pushes each commit via its `post-commit` hook, so pushing is not a step of this command.

The top-level `prog/` repo ending up fully committed is the priority. Nested-repo commits are secondary/supporting — their job is to give the top-level commit a clean, described change to pick up.

---

## Step 1 — Discover projects and diff (via script)

Run `commands/commit-sweep-scan.sh <prog-root> <report-path>` (report path can be a scratch file — it's a transient artifact, not something to commit). This single fast pass enumerates `projects/*`, `modules/*`, `games/*`, detects nested git repos (`.git` directory present) vs. plain tracked content, captures each changed project's `git status`/`git diff` (full diff if small, `--stat` only above a line-count threshold — inspect those manually), lists each project's `plans/done/` filenames, flags loose files outside any detected project directory, and does a cheap advisory grep for secret-shaped content.

Read the resulting report file in full — this replaces manually running `git status`/`git diff`/`cd` per project.

---

## Step 2 — Per-project analysis

For each project the report shows has changes:

1. If the report flagged the diff as over the size threshold, run `git diff` yourself for that project to inspect it before drafting a message — don't guess from `--stat` alone.
2. Use the listed `plans/done/` filenames to decide whether to read a specific plan's content and understand *why* the diffed files changed — the same judgment `/execute`'s commit step already applies per-plan. Reading plan content itself is still your job; the script only lists filenames.
3. If a project's changes don't map cleanly to any `plans/done/` file (experimental/WIP changes, or no `plans/` folder at all), summarize directly from the diff instead.
4. Draft exactly one commit message per project (single concise imperative line, ≤50 chars, no body, no bullet points, no "Co-Authored-By" trailer — per the global commit style).

The report's secret-content flag is advisory only, not a substitute for Step 4's manual review before staging.

---

## Step 3 — Present the full plan, single approval gate

Show the user every project that has uncommitted changes: its path, its detected repo type (nested repo vs. top-level-only), and its drafted commit message. Flag any untracked files you can't confidently attribute to a plan or an obvious change, rather than silently folding them into a commit.

Do NOT stage or commit anything yet. Wait for one explicit go-ahead covering the whole sweep — do not ask for approval again per project once given.

---

## Step 4 — Execute commits (via script)

Before writing anything: for each project, review its diff (already read in Step 2) for anything that looks like a secret or unexpected large binary (per the git safety protocol). This manual review is the real safety gate — do it now, before the plan file below is written, not after.

Then write the approved project→message list to a plan file (scratch path, tab-separated, one line per project): `<project-relative-path>\t<nested|top-level|both>\t<commit message>`. Use scope `both` for any nested repo (always — a nested repo's own commit must happen before the top-level one can pick up its changes), `top-level` for a project with no nested repo, and `nested` only in the rare case you want the inner repo committed without touching the top level yet.

Run `commands/commit-sweep-apply.sh <prog-root> <plan-file>` to execute it. The script never uses `--no-verify` and never pushes itself — but `prog/`'s `post-commit` hook does, so expect an `auto-push: pushed master → origin` line after each top-level commit; if a commit fails anywhere (hook rejection, bad plan line), it stops immediately and reports which project and why, leaving every later project in the plan untouched. Re-run `--dry-run` first if you want to sanity-check the plan's staging/commit sequence before committing for real.

If the script reports a failure, treat it the same as before: report the failed project to the user and stop — don't try to work around it by re-running with adjusted scope without understanding why it failed.

---

## Step 5 — Final verification

After all projects are processed, run `git status --porcelain` at the top level of `prog/` — it must be empty. If anything remains uncommitted (e.g. a loose root-level file outside any detected project directory), report it explicitly rather than treating the sweep as fully done.

---

## Step 6 — Confirm the push landed

`prog/.git/hooks/post-commit` pushes every top-level commit to `origin` as it is made, so by this point the sweep's commits are normally already on GitHub. Nested repos have no such hook — they stay local-only, as before.

Check the apply script's output for any `auto-push: push FAILED` line, and confirm with `git status -sb` at the top level that `master` is not ahead of `origin/master`. If it is ahead (push failed, or the hook was skipped mid-rebase), report that and run `git push origin master` once at the end.
