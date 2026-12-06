#!/bin/bash
# spec-guard — the first line protecting a project's THEORETICAL tier.
#
# A project may hold a `spec/` folder: the documents the code is built against.
# The rule that folder exists for, in one sentence:
#
#     When this document and the code disagree, the CODE is wrong.
#
# That is the opposite of a module doc, which describes code and yields to it.
# A spec is only worth having if it cannot be quietly edited to match whatever
# was just built — so this hook refuses writes to it unless the owner has
# granted them, and the grant is a file the owner (or the referee session,
# quoting the grant) creates and removes.
#
# WHAT IT IS NOT: this stops rationalisation, not malice. An agent determined to
# get around it can — it may create the unlock itself, and the shell matching is
# a heuristic rather than a sandbox. What it stops is the boring failure — a
# moved path, a link fix, a tidy-up — which is exactly where a prose-only rule
# was going to fail. The property that holds: the tier cannot be edited by
# ACCIDENT, and cannot be edited without leaving a record saying somebody meant
# to.
#
# GENERIC BY CONSTRUCTION: it fires only where a `spec/` folder sits beside a
# `CLAUDE.md`. Every project without one pays a few milliseconds and nothing
# else.
#
# Reads are never blocked. Read, Grep, Glob, cat, git diff, git log all pass.
#
# Source of truth: projects/claude code/hooks/spec-guard.sh — deployed to
# prog/.claude/hooks/ by that folder's deploy.sh. Edit the source, not the copy.

set -uo pipefail

payload="$(cat)"

# jq is the only dependency. Without it the hook must FAIL OPEN rather than
# block every edit in every project — a guard that breaks the tool for everyone
# when a dependency is missing gets deleted, and then there is no guard at all.
if ! command -v jq >/dev/null 2>&1; then
  exit 0
fi

tool="$(printf '%s' "$payload" | jq -r '.tool_name // empty')"
case "$tool" in
  Edit|Write|MultiEdit|NotebookEdit|Bash) ;;
  *) exit 0 ;;
esac

# project_root_of <path> — the nearest ancestor directory that holds a CLAUDE.md
# AND a spec/ directory. Empty when the path is in no such project, which is the
# common case and the fast exit.
project_root_of() {
  local d
  d="$(dirname "$1")"
  while [ "$d" != "/" ] && [ -n "$d" ]; do
    if [ -f "$d/CLAUDE.md" ] && [ -d "$d/spec" ]; then
      printf '%s' "$d"
      return 0
    fi
    d="$(dirname "$d")"
  done
  return 1
}

# refuse <path> <root> — exit 2 so Claude Code feeds stderr back to the model.
# The message must say what to do instead, or the model retries the same edit.
refuse() {
  cat >&2 <<EOF
spec-guard: $1 is in the theoretical tier (spec/ or VISION.md), which is written
only under the owner's grant. Do not retry as-is.
  - Found the spec wrong? Write the proposal in "spec inbox.md" and report
    it. A defect in the spec costs a note, not an edit.
  - Need it changed? Ask the owner. If the grant is given, it is recorded by
    creating $2/.spec-unlock containing the owner's words, and removed after.
  - Only describing what the code does? That belongs in a module .md, which is
    not protected.
EOF
  exit 2
}

# unlocked <root> — the grant. Non-empty is required: a grant with no words is
# not a grant, and an empty file is what a stray `touch` produces.
unlocked() {
  [ -s "$1/.spec-unlock" ]
}

# protected_path <path> — is this path in the theoretical tier, or part of the
# guard itself? Prints the project root when it is.
#
# The guard's OWN parts are protected too. A hook an agent may rewrite is not a
# hook, and neither is one whose unlock file anybody can create.
protected_path() {
  local p root seg
  p="$(realpath -m "$1" 2>/dev/null)" || return 1
  [ -n "$p" ] || return 1

  case "$p" in
    */.claude/hooks/spec-guard.sh|*/.claude/settings.json)
      # The guard's own machinery, and it stays protected: rewriting either
      # disables every later check PERMANENTLY and INVISIBLY, and nobody would
      # notice it had stopped working.
      #
      # The unlock file is deliberately NOT in this list, though the first
      # version had it. Guarding it deadlocked the whole design: nothing could
      # create the grant, so the tier was unwritable by ANY agent — tolerable on
      # the owner's laptop, fatal in a remote session where the owner has no
      # shell, which is where most of this work happens. The grant is temporary
      # and VISIBLE (a file, carrying the owner's words, never committed); the
      # hook is permanent and silent. Only the second needs locking.
      #
      # What survives: unlocking cannot happen by ACCIDENT. An agent must
      # knowingly write a file saying the owner granted this. The tidy-up, the
      # moved path, the link fix — none of them stop to do that, and those are
      # the failures this exists to prevent.
      seg="$(dirname "$p")"
      while [ "$seg" != "/" ] && [ -n "$seg" ]; do
        if [ -f "$seg/CLAUDE.md" ]; then printf '%s' "$seg"; return 0; fi
        seg="$(dirname "$seg")"
      done
      printf '%s' "$(dirname "$p")"
      return 0
      ;;
  esac

  root="$(project_root_of "$p")" || return 1
  # In the tier: anything under <root>/spec/, or <root>/VISION.md.
  case "$p" in
    "$root"/spec/*|"$root"/VISION.md) printf '%s' "$root"; return 0 ;;
  esac
  return 1
}

if [ "$tool" = "Bash" ]; then
  cmd="$(printf '%s' "$payload" | jq -r '.tool_input.command // empty')"
  # A heuristic, and deliberately a loose one. FALSE POSITIVES ARE ACCEPTED:
  # the cost is an agent reading with Read instead, or the owner unlocking. A
  # false NEGATIVE is a silent edit to the spec, which is the thing this exists
  # to prevent.
  # The unlock file is NOT in this list, matching the Edit/Write side: the grant
  # may be created either way, and an asymmetry between the two would only mean
  # an agent that hit the refusal reached for the other tool.
  case "$cmd" in
    *spec/*|*VISION.md*) ;;
    *) exit 0 ;;
  esac
  # WORD-BOUNDED, and that matters more than it looks. A plain substring match
  # fires on `git add -A` (which contains "dd ") and on `perform ` (which ends
  # in "rm "), so ordinary commands that merely MENTION the tier were refused —
  # measured, not imagined: it blocked this guard's own commit.
  if [[ "$cmd" =~ (^|[^a-zA-Z-])(tee|mv|cp|rm|patch|truncate|touch|install|dd)[[:space:]] ]] \
     || [[ "$cmd" =~ (sed|perl)[[:space:]]+-i ]] \
     || [[ "$cmd" =~ git[[:space:]]+(mv|rm|checkout|restore)([[:space:]]|$) ]] \
     || [[ "$cmd" =~ \>[[:space:]]*[^[:space:]]*(spec/|VISION\.md) ]]; then
    # A redirect counts only when its TARGET is in the tier. Matching a bare
    # ">" fired on every `2>/dev/null` in a command that merely mentioned the
    # tier — which is most of them, and it refused the survey that was trying
    # to find out what still needed doing.
    # Find a root to name in the message: the cwd's project if there is one.
    root="$(project_root_of "$PWD/x" 2>/dev/null || printf '%s' "$PWD")"
    if unlocked "$root"; then exit 0; fi
    refuse "a shell command writing to the theoretical tier" "$root"
  fi
  exit 0
fi

file="$(printf '%s' "$payload" | jq -r '.tool_input.file_path // empty')"
[ -n "$file" ] || exit 0

if root="$(protected_path "$file")"; then
  if unlocked "$root"; then exit 0; fi
  refuse "$file" "$root"
fi
exit 0
