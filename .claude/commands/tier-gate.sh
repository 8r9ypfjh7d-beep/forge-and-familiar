#!/usr/bin/env bash
#
# tier-gate.sh — the two checks a project gets for having a protected tier,
# in a form any project can call.
#
#   ./tier-gate.sh <project-root>
#
# It reads two things and changes nothing:
#
#   1. THE INBOX. Entries the architect still owes an answer, and — the case
#      that actually bites — entries carrying NO status line at all.
#   2. PLANS THAT CARRY KNOWN CODE DEFECTS. A plan whose stages are defects is
#      work the code already owes, but in plans/ it looks identical to a
#      feature nobody has started.
#
# WHY THIS IS A SCRIPT AND NOT A PARAGRAPH IN A COMMAND
#
# Both are conventions, and a convention with no trigger measures memory. The
# rule "the architect runs at every stage boundary" was missed at three
# consecutive boundaries — not because anyone disagreed with it, but because
# nothing ASKED. It stopped being missed the day a script printed it where
# every commit already looks. The same argument applies to a known defect: the
# only thing keeping one alive is whoever remembers it, and sessions end.
#
# /protect-spec sets up the tier. Without this, a project gets the conventions
# and none of the enforcement.
#
# HOW A PROJECT USES IT
#
#   Call it from the project's own gate, wherever that is:
#       "$PROG/projects/claude code/commands/tier-gate.sh" "$ROOT" || FAILED=1
#   It prints its own sections in the same shape as the rest of a gate run.
#
# EXIT: 0 when nothing is malformed; 1 when something is. An OPEN inbox entry
# or an open defect is NOT a failure — you must be able to commit unrelated
# work while either is outstanding. A MALFORMED one is, because it is
# one line from being correct and reads as clean until fixed.

set -uo pipefail

ROOT="${1:-.}"
[ -d "$ROOT" ] || { printf 'tier-gate: no such directory: %s\n' "$ROOT" >&2; exit 2; }

FAILED=0
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

step() { printf '\n=== %s\n' "$1"; }
ok()   { printf '    OK    %s\n' "$1"; }
bad()  { printf '    FAIL  %s\n' "$1"; FAILED=1; }
note() { printf '    --    %s\n' "$1"; }

# The inbox's filename is the project's to choose; these are the names in use.
INBOX=""
for cand in "$ROOT/spec inbox.md" "$ROOT/spec suggestions.md"; do
  [ -f "$cand" ] && { INBOX="$cand"; break; }
done

# ------------------------------------------------------------------ inbox
if [ -n "$INBOX" ]; then
  step "the tier's inbox"
  # Classify each `##` entry by the FIRST status-shaped line under it.
  #
  # Two things here were learned on real data, both worth keeping:
  #
  #   - ACCEPT ANY SPELLING. Matching only "`OPEN`" failed within the hour: a
  #     reviewer wrote "**OPEN**" and the check reported "nothing open" over a
  #     live entry.
  #   - COUNT THE ENTRIES WITH NO STATUS AT ALL. That is the dangerous case —
  #     an unanswered entry that reads as answered. Three were found by hand
  #     before this existed.
  #
  # Titles go to FILES, never through eval: a heading legitimately contains
  # backticks, and eval ran them as commands the first time this was written.
  # Nothing derived from a document should reach a shell.
  : >"$OUT/open"; : >"$OUT/unstated"
  awk '
    function flush() { if (h != "" && st == "") print h > UNS }
    /^## / { flush(); h = substr($0, 4); st = ""
             if (h == "How to use it") { h = "" }      # the file header, not an entry
             next }
    h != "" && st == "" {
      line = $0; gsub(/[`*_]/, "", line)
      if (line ~ /^(DECIDED|APPLIED|BUILT|SUPERSEDED)/) { st = "settled" }
      else if (line ~ /^OPEN/)    { st = "open"; print h > OPN }
      else if (line ~ /^Retired/) { st = "retired" }
    }
    END { flush() }
  ' OPN="$OUT/open" UNS="$OUT/unstated" "$INBOX"

  open_n=$(wc -l < "$OUT/open" 2>/dev/null || true); open_n=${open_n:-0}
  unst_n=$(wc -l < "$OUT/unstated" 2>/dev/null || true); unst_n=${unst_n:-0}

  if [ "$unst_n" -gt 0 ]; then
    bad "$unst_n entr$([ "$unst_n" = 1 ] && echo y || echo ies) with NO status line — unanswered but invisible:"
    sed 's/^/          - /' "$OUT/unstated" | cut -c1-78
    printf '          Every entry carries one of OPEN / DECIDED / APPLIED /\n'
    printf '          BUILT / SUPERSEDED. Without it the entry is neither\n'
    printf '          queued nor retired, and nothing will ever look at it.\n'
  fi
  if [ "$open_n" -eq 0 ] && [ "$unst_n" -eq 0 ]; then
    ok "nothing open — the architect has answered everything filed"
  elif [ "$open_n" -gt 0 ]; then
    note "$open_n OPEN entr$([ "$open_n" = 1 ] && echo y || echo ies):"
    sed 's/^/          - /' "$OUT/open" | cut -c1-78
    note "/architect answers these. It runs at a STAGE BOUNDARY on a non-empty"
    note "inbox — not mid-stage, not at all when empty — and it needs the"
    note "owner's words in .spec-unlock. Building on an unanswered design"
    note "entry is how one gets answered after the code rests on it."
  fi
fi

# ---------------------------------------------------------------- defects
# A plan carrying code defects says so on a status line in its first 20 lines:
#     Status: DEFECTS OPEN - 2 stages
#     Status: DEFECTS CLOSED
# /execute updates it as stages close; when the last lands the plan moves to
# plans/done/ and drops off this report by itself.
if [ -d "$ROOT/plans" ]; then
  : >"$OUT/defects.open"; : >"$OUT/defects.unstated"
  for p in "$ROOT"/plans/*.md; do
    [ -f "$p" ] || continue
    if head -20 "$p" | grep -qiE '^[[:space:]>*`]*Status:[[:space:]*`]*DEFECTS'; then
      head -20 "$p" | grep -qiE 'Status:[[:space:]*`]*DEFECTS[[:space:]*`]*OPEN' \
        && basename "$p" >>"$OUT/defects.open"
    else
      # No status line. Only a plan that NAMES defect stages is missing one —
      # an ordinary feature plan is not required to carry this.
      grep -qiE '^##+ .*Stage ' "$p" && grep -qi 'CODE-DEFECT' "$p" \
        && basename "$p" >>"$OUT/defects.unstated"
    fi
  done
  open_d=$(wc -l < "$OUT/defects.open" 2>/dev/null || true); open_d=${open_d:-0}
  unst_d=$(wc -l < "$OUT/defects.unstated" 2>/dev/null || true); unst_d=${unst_d:-0}

  if [ "$open_d" -gt 0 ] || [ "$unst_d" -gt 0 ]; then
    step "code defects with no fix yet"
    if [ "$open_d" -gt 0 ]; then
      note "$open_d plan$([ "$open_d" = 1 ] && echo '' || echo s) carrying open defects:"
      sed 's/^/          - /' "$OUT/defects.open" | cut -c1-78
      note "These are obligations the code already fails, not future features."
      note "/execute <plan> runs one. A stage blocked on an inbox entry waits"
      note "for the architect first — building it means a builder picks the"
      note "reading the inbox exists to prevent."
    fi
    if [ "$unst_d" -gt 0 ]; then
      bad "$unst_d plan$([ "$unst_d" = 1 ] && echo '' || echo s) name CODE-DEFECT stages but carry NO Status line:"
      sed 's/^/          - /' "$OUT/defects.unstated" | cut -c1-78
      printf '          Add as the second line: Status: DEFECTS OPEN - <n> stages\n'
      printf '          Without it the defects are invisible to this check.\n'
    fi
  fi
fi

exit "$FAILED"
