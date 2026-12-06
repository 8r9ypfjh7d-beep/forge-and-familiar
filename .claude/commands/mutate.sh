#!/usr/bin/env bash
#
# mutate.sh — run ONE mutation under the protocol /execute's "Mutation testing"
# section describes, mechanically rather than on trust.
#
#   Break a guard on purpose, confirm the test that claims to protect it goes
#   RED, put the file back, and prove it went back.
#
# WHY THIS IS A SCRIPT AND NOT A CHECKLIST
#
# The checklist has been followed wrongly. A verifier once read "restore" as
# "match the commit", ran git against an uncommitted tree, reverted an
# implementation plus five security fixes, deleted a test file it judged
# broken, and reported success. This script cannot do that: it never invokes
# git, it restores from a copy it made itself, and it refuses to claim success
# unless the md5 of the restored file matches the md5 it took before touching
# anything.
#
# It also closes the two failures that make a hand-run mutation lie:
#
#   - A SED THAT MATCHED NOTHING. The file is unchanged, the test passes, and
#     the run reads as "the guard is fine" when nothing was ever broken. This
#     script diffs before and after and aborts if the mutation was a no-op.
#   - A TEST THAT WAS ALREADY RED. Then "it went red" proves nothing. This
#     script runs the test BEFORE mutating and refuses to continue unless it
#     starts green.
#
# And it runs the mutation N times (default 5), because a guard that fires on
# a coin flip — map iteration order is the usual culprit — looks sound at
# -count=1. Anything short of N/N red is a test that does not guard its claim.
#
# USAGE
#
#   mutate.sh --file <path> --sed <expr> --test <regex> --pkg <dir> \
#             [--count N] [--cmd <template>]
#
#   --file   the source file to break
#   --sed    a sed expression applied in place, e.g. '42s/!= nil/== nil/'
#   --test   the test name regex expected to go red
#   --pkg    the package/directory to run the tests in
#   --count  how many times to run the mutated test (default 5)
#   --cmd    the test command template; {TEST} and {PKG} are substituted.
#            Default is Go: go test -count=1 -run {TEST} {PKG}
#            For another language, pass your own, e.g.
#              --cmd 'pytest -k {TEST} {PKG}'
#
# EXIT STATUS
#   0  the mutation went red N/N and the file was restored (md5 verified)
#   1  the guard is NOT proven — red fewer than N times, or a setup failure
#   2  DANGER: the restore did not verify. The backup path is printed. Do not
#      commit; put the file back by hand from that path.
#
# This script NEVER runs git. Restoring is `cp` from its own backup, which is
# the whole point.

set -uo pipefail

die() { printf '\nmutate: %s\n' "$*" >&2; exit 1; }

FILE=""; SED_EXPR=""; TEST=""; PKG=""; COUNT=5
CMD='go test -count=1 -run {TEST} {PKG}'

while [ $# -gt 0 ]; do
  case "$1" in
    --file)  FILE="${2:-}";     shift 2 ;;
    --sed)   SED_EXPR="${2:-}"; shift 2 ;;
    --test)  TEST="${2:-}";     shift 2 ;;
    --pkg)   PKG="${2:-}";      shift 2 ;;
    --count) COUNT="${2:-}";    shift 2 ;;
    --cmd)   CMD="${2:-}";      shift 2 ;;
    -h|--help) sed -n '2,60p' "$0"; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -n "$FILE" ]     || die "--file is required"
[ -n "$SED_EXPR" ] || die "--sed is required"
[ -n "$TEST" ]     || die "--test is required"
[ -n "$PKG" ]      || die "--pkg is required"
[ -f "$FILE" ]     || die "no such file: $FILE"
case "$COUNT" in ''|*[!0-9]*) die "--count must be a number" ;; esac
[ "$COUNT" -ge 1 ] || die "--count must be at least 1"

# run_test runs the command and keeps its output, because an exit code alone
# cannot tell a verdict from a non-verdict. Three things exit non-zero here:
# the test ran and failed, the package did not BUILD, and the test name matched
# nothing. Only the first proves anything, and reporting either of the other
# two as "red" is how a mutation that broke the SYNTAX gets reported as
# "RED 5/5 -> the guard holds" while nothing was ever exercised.
LAST_OUT=""
#
# {TEST} and {PKG} are substituted SHELL-QUOTED, so a --cmd template must not
# put quotes round them itself. Unquoted was the older behaviour and it silently
# corrupted a verdict: a --test regex with an alternation, `TestA|TestB`, became
# a PIPE under eval, the second name ran as a command that does not exist, the
# run exited non-zero and the script reported `baseline RED` about a suite that
# was green. That is this script's own failure mode — an exit code standing in
# for a verdict — arriving through the one line that builds the command.
run_test() {
  local c="${CMD//\{TEST\}/$(printf '%q' "$TEST")}"
  c="${c//\{PKG\}/$(printf '%q' "$PKG")}"
  LAST_OUT="$(eval "$c" 2>&1)"
}

# why_no_verdict echoes a reason when the last run produced no verdict, and
# nothing when it did. The patterns are Go's and pytest's; a --cmd for some
# other runner simply matches none of them and behaves as this script did
# before, so an unrecognised runner loses the check rather than gaining a
# wrong answer from it.
why_no_verdict() {
  case "$LAST_OUT" in
    *"[build failed]"*|*"build failed"*|*"cannot find main module"*|\
    *"no required module provides"*|*"undefined:"*|*"syntax error"*|\
    *"ImportError"*|*"ERROR collecting"*)
      printf 'the package did not BUILD' ;;
    *"no tests to run"*|*"no test files"*|*"no tests ran"*)
      printf 'the name %s matched no test' "$TEST" ;;
  esac
}

BACKUP_DIR="$(mktemp -d)"
BACKUP="$BACKUP_DIR/$(basename "$FILE")"
cp -p "$FILE" "$BACKUP" || die "could not back up $FILE"
BEFORE_MD5="$(md5sum "$FILE" | awk '{print $1}')"

printf 'mutate: %s\n' "$FILE"
printf '  backup   %s\n' "$BACKUP"
printf '  md5      %s\n' "$BEFORE_MD5"

# ---------------------------------------------------------------- baseline
# A test that is already failing cannot prove anything by failing again.
printf '  baseline '
if run_test; then
  # A run that exits 0 is not yet a pass: `go test -run NoSuchName` is green
  # and empty, which would make every mutation below "not proven" and blame
  # the test for a typo in its name.
  WHY="$(why_no_verdict)"
  if [ -n "$WHY" ]; then
    printf 'NO VERDICT\n'
    cp -p "$BACKUP" "$FILE"
    die "$WHY — nothing ran, so nothing can be proven here"
  fi
  printf 'GREEN\n'
else
  WHY="$(why_no_verdict)"
  if [ -n "$WHY" ]; then printf 'NO VERDICT\n'; else printf 'RED\n'; fi
  cp -p "$BACKUP" "$FILE"
  if [ -n "$WHY" ]; then
    die "$WHY — nothing ran, so nothing can be proven here"
  fi
  die "the test is RED BEFORE the mutation — fix that first; it can prove nothing here"
fi

# ---------------------------------------------------------------- mutate
sed -i "$SED_EXPR" "$FILE" || { cp -p "$BACKUP" "$FILE"; die "sed failed"; }

if cmp -s "$FILE" "$BACKUP"; then
  cp -p "$BACKUP" "$FILE"
  die "the sed expression changed NOTHING — the guard was never broken, so a passing test here would be meaningless"
fi
printf '  mutated  yes (file differs from backup)\n'

# ---------------------------------------------------------------- observe
RED=0
for i in $(seq 1 "$COUNT"); do
  if run_test; then printf '  run %-2s   GREEN\n' "$i"
  else
    # A red from a broken build is the dangerous one: it is red every time, so
    # it reaches the verdict below as RED 5/5 -> "the guard holds", certifying
    # a guard that was never exercised. The sed broke the syntax, not the rule.
    WHY="$(why_no_verdict)"
    if [ -n "$WHY" ]; then
      printf '  run %-2s   NO VERDICT\n' "$i"
      cp -p "$BACKUP" "$FILE"
      printf '%s\n' "$LAST_OUT" | head -20 >&2
      die "$WHY AFTER the mutation — the sed broke the code, not the guard. This is not a passing mutation; fix the expression and run it again."
    fi
    printf '  run %-2s   red\n' "$i"; RED=$((RED + 1))
  fi
done

# ---------------------------------------------------------------- restore
cp -p "$BACKUP" "$FILE" || { printf '\nmutate: RESTORE FAILED. Backup: %s\n' "$BACKUP" >&2; exit 2; }
AFTER_MD5="$(md5sum "$FILE" | awk '{print $1}')"

printf '\n  before   %s\n  after    %s\n' "$BEFORE_MD5" "$AFTER_MD5"
if [ "$BEFORE_MD5" != "$AFTER_MD5" ]; then
  printf '\nmutate: RESTORE DID NOT VERIFY — the file is NOT what it was.\n' >&2
  printf 'mutate: put it back by hand from %s and do not commit.\n' "$BACKUP" >&2
  exit 2
fi
printf '  restored VERIFIED (md5 pair matches)\n'
rm -rf "$BACKUP_DIR"

# ---------------------------------------------------------------- verdict
printf '\n  RED %s/%s  ' "$RED" "$COUNT"
if [ "$RED" -eq "$COUNT" ]; then
  printf -- '-> the guard holds: breaking it fails the test every time.\n'
  exit 0
fi
printf -- '-> NOT PROVEN.\n'
if [ "$RED" -eq 0 ]; then
  printf '  The test passed with the guard broken. It does not test this code.\n'
else
  printf '  The test failed only sometimes — it does not reliably guard this claim.\n'
fi
printf '  Rewrite the test and say so; do not report this mutation as passing.\n'
exit 1
