#!/usr/bin/env bash
#
# consice-doc-scan.sh — the file inventory for /consice-doc, with the files that
# are not documentation removed BEFORE the agent sees them.
#
# WHY THIS IS A SCRIPT
#
# Not for the arithmetic — sorting by bytes and sorting by tokens give the same
# order, so the ~4 chars/token conversion changes no decision. It is for the
# FILTERING. /consice-doc decides what to delete, and it used to be handed every
# file and asked to remember a skip list from Step 0, several thousand tokens
# earlier. What the agent never sees, it cannot audit by mistake.
#
# It REPORTS every exclusion rather than silently dropping it. A filter that
# hides a file without saying so is worse than no filter: the agent cannot then
# tell you the list is wrong, and a doc that should be audited is invisible
# forever.
#
# USAGE
#   consice-doc-scan.sh <project-root> [--include <path>]...
#
#   --include   audit this path even though a rule skips it. Repeatable.
#               The escape hatch: some project will want its roadmap audited.
#
# EXIT 0 always unless the project root is unreadable; this reads and prints.

set -uo pipefail

ROOT="${1:-}"
[ -n "$ROOT" ] || { echo "usage: consice-doc-scan.sh <project-root> [--include <path>]..." >&2; exit 1; }
[ -d "$ROOT" ] || { echo "consice-doc-scan: not a directory: $ROOT" >&2; exit 1; }
shift

INCLUDE=()
while [ $# -gt 0 ]; do
  case "$1" in
    --include) INCLUDE+=("${2:?--include needs a path}"); shift 2 ;;
    *) echo "consice-doc-scan: unknown argument: $1" >&2; exit 1 ;;
  esac
done

cd "$ROOT" || exit 1
ROOT_ABS="$PWD"

# ---------------------------------------------------------------- the rules
# HOUSE CONVENTIONS. These are not documentation anywhere in this tree, and the
# commands that create them say so: /new-plan writes plans/, /add-idea writes
# ideas.md, /roadmap writes ROADMAP.md, /vision writes VISION.md. Measured
# across the projects here, plans/ appears in 8 of 11 and ideas.md in 10 of 11 —
# they are conventions, not one project's habit.
#
# They are owner-facing records of intent, not docs an agent reads instead of
# code, so the whole premise of /consice-doc ("would a reader be missing
# something they need to do the task?") does not apply to them.
DEFAULT_SKIP=(
  "plans"                        # /new-plan — plan files, .run-log.md, done/
  "ideas.md"                     # /add-idea
  "ROADMAP.md"                   # /roadmap — sequence, not reference
  "VISION.md"                    # /vision — direction; also often tier-protected
  "spec"                         # the protected theoretical tier
  "spec inbox.md"          # the tier's inbox
  "spec inbox history.md"  # settled inbox entries
  "visions"                      # owner research notes
  "style_reference"              # design source material
  "debriefs"                     # session retrospectives
  "build" "archives" "node_modules" ".git" ".dart_tool" "__pycache__"
  # This command's own scratch files. Step 0 deletes them, so auditing them is
  # auditing the last run's notes — found by running this script on a project
  # mid-audit and seeing 27 KB of its own findings offered as a candidate.
  "_concise_doc_findings.md" "_reviewer_changes.md" "quick-session-save.md"
)

# The PROJECT's own list extends the defaults: every `- \`path\`` bullet under a
# "Non-Documentation Files" heading in its CLAUDE.md.
PROJECT_SKIP=()
if [ -f CLAUDE.md ]; then
  while IFS= read -r line; do
    PROJECT_SKIP+=("$line")
  done < <(awk '
    /^## Non-Documentation Files/ {inside=1; next}
    /^## / {inside=0}
    inside && /^- `/ {
      line=$0
      sub(/^- `/, "", line)
      sub(/`.*/, "", line)
      sub(/\/$/, "", line)
      if (line != "") print line
    }
  ' CLAUDE.md)
fi

skipped_by() {  # path -> the rule that skips it, or empty
  local p="$1" rule
  for rule in "${INCLUDE[@]:-}"; do
    [ -n "$rule" ] || continue
    case "$p" in "$rule"|"$rule"/*) printf ''; return 0 ;; esac
  done
  for rule in "${DEFAULT_SKIP[@]}"; do
    case "$p" in "$rule"|"$rule"/*) printf 'default:%s' "$rule"; return 0 ;; esac
  done
  for rule in "${PROJECT_SKIP[@]:-}"; do
    [ -n "$rule" ] || continue
    case "$p" in "$rule"|"$rule"/*) printf 'CLAUDE.md:%s' "$rule"; return 0 ;; esac
  done
  printf ''
}

# ------------------------------------------------------------------- gather
declare -A SKIP_COUNT SKIP_BYTES
AUDIT=()
audit_bytes=0

while IFS= read -r -d '' f; do
  p="${f#./}"
  size=$(stat -c%s "$f" 2>/dev/null) || continue
  rule="$(skipped_by "$p")"
  if [ -n "$rule" ]; then
    SKIP_COUNT["$rule"]=$(( ${SKIP_COUNT["$rule"]:-0} + 1 ))
    SKIP_BYTES["$rule"]=$(( ${SKIP_BYTES["$rule"]:-0} + size ))
  else
    AUDIT+=("$size	$p")
    audit_bytes=$(( audit_bytes + size ))
  fi
done < <(find . -type f -name '*.md' -print0 2>/dev/null)

# ------------------------------------------------------------------- report
echo "SKIPPED — not documentation, never audit candidates"
if [ ${#SKIP_COUNT[@]} -eq 0 ]; then
  echo "    (nothing matched a skip rule)"
else
  # Read line by line: a rule can contain spaces ("spec inbox.md"), and
  # an unquoted $(...) loop splits it into two rules that then index nothing.
  while IFS= read -r rule; do
    printf '    %-34s %3d files  %9d bytes\n' \
      "$rule" "${SKIP_COUNT["$rule"]}" "${SKIP_BYTES["$rule"]}"
  done < <(printf '%s\n' "${!SKIP_COUNT[@]}" | sort)
fi
if [ ${#INCLUDE[@]} -gt 0 ] && [ -n "${INCLUDE[0]:-}" ]; then
  printf '    un-skipped by --include: %s\n' "${INCLUDE[*]}"
fi
echo
echo "These are listed so you can see what was hidden. If one of them SHOULD be"
echo "audited, re-run with --include <path>; do not audit it by reaching around"
echo "this list."
echo

echo "DOCS TO AUDIT — ${#AUDIT[@]} files, $audit_bytes bytes (~$(( audit_bytes / 4 )) tokens)"
echo
printf '%s\n' "${AUDIT[@]}" | sort -rn | awk -F'\t' '{printf "    %9d  %s\n", $1, $2}'

# Code, for SCALE only — never a candidate. "946 KB of docs" means nothing
# until you know whether the code is 200 KB or 4 MB; the ratio is what says
# whether the docs are heavy.
code_files=0 code_bytes=0
while IFS= read -r -d '' f; do
  p="${f#./}"
  [ -n "$(skipped_by "$p")" ] && continue
  size=$(stat -c%s "$f" 2>/dev/null) || continue
  code_files=$(( code_files + 1 )); code_bytes=$(( code_bytes + size ))
done < <(find . -type f \( -name '*.go' -o -name '*.py' -o -name '*.dart' \
  -o -name '*.js' -o -name '*.ts' -o -name '*.sh' -o -name '*.c' -o -name '*.h' \
  -o -name '*.cpp' -o -name '*.rs' -o -name '*.java' \) -print0 2>/dev/null)

echo
if [ "$code_bytes" -gt 0 ]; then
  printf 'CODE, for scale only — %d files, %d bytes (~%d tokens)\n' \
    "$code_files" "$code_bytes" "$(( code_bytes / 4 ))"
  printf '    docs are %d%% the size of the code\n' \
    "$(( audit_bytes * 100 / code_bytes ))"
else
  echo "CODE — none found; the docs total above stands on its own."
fi
