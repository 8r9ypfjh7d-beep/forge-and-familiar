#!/bin/bash
# Executes a pre-approved commit-sweep plan. Never decides what/whether to commit —
# stages and commits exactly what the plan file says, in order, stopping on first failure.
# Never pushes, never uses --no-verify.
#
# Usage: commit-sweep-apply.sh [--dry-run] <prog-root> <plan-file>
#
# Plan file format: one line per project, tab-separated:
#   <project-relative-path>\t<nested|top-level|both>\t<commit message>
# Blank lines and lines starting with # are ignored.
set -euo pipefail

DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
  shift
fi

PROG_ROOT="$(cd "${1:?prog-root required}" && pwd)"
PLAN_FILE="${2:?plan-file required}"

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

cd "$PROG_ROOT"

line_no=0
while IFS=$'\t' read -r project scope message || [ -n "$project" ]; do
  line_no=$((line_no + 1))
  [ -z "$project" ] && continue
  case "$project" in \#*) continue ;; esac

  if [ -z "${scope:-}" ] || [ -z "${message:-}" ]; then
    echo "ERROR: plan line $line_no malformed (need <path>\\t<scope>\\t<message>): $project" >&2
    exit 1
  fi

  case "$scope" in
    nested|top-level|both) ;;
    *)
      echo "ERROR: plan line $line_no has invalid scope '$scope' (must be nested|top-level|both)" >&2
      exit 1
      ;;
  esac

  if [ ! -d "$PROG_ROOT/$project" ]; then
    echo "ERROR: project directory does not exist: $project (plan line $line_no)" >&2
    exit 1
  fi

  if [ "$scope" = "top-level" ] && [ -d "$PROG_ROOT/$project/.git" ]; then
    if [ -n "$(cd "$PROG_ROOT/$project" && git status --porcelain)" ]; then
      echo "ERROR: plan line $line_no requests scope 'top-level' but $project is a nested repo with uncommitted changes — use 'both' so the nested repo is committed first, otherwise the top-level commit can't pick up its changes" >&2
      exit 1
    fi
  fi

  if { [ "$scope" = "nested" ] || [ "$scope" = "both" ]; }; then
    if [ ! -d "$PROG_ROOT/$project/.git" ]; then
      echo "ERROR: plan line $line_no requests scope '$scope' but $project has no .git" >&2
      exit 1
    fi
    echo "== $project (nested repo) =="
    (
      cd "$PROG_ROOT/$project"
      run git add -A -- .
      run git commit -m "$message"
    ) || { echo "ERROR: commit failed in nested repo $project — stopping, later projects untouched" >&2; exit 1; }
  fi

  if { [ "$scope" = "top-level" ] || [ "$scope" = "both" ]; }; then
    echo "== $project (top-level prog/ repo) =="
    (
      cd "$PROG_ROOT"
      run git add -A -- "$project"
      run git commit -m "$message"
    ) || { echo "ERROR: commit failed in top-level repo for $project — stopping, later projects untouched" >&2; exit 1; }
  fi
done < "$PLAN_FILE"

echo "Done."
