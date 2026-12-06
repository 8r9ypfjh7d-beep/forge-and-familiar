#!/bin/bash
# Tests for rename-across.sh — run this after ANY change to the script.
#
#   bash "projects/claude code/commands/rename-across-test.sh"
#
# Fixtures are built in a temp dir and removed; nothing in the repo is touched.
#
# The halves that matter, and why each exists:
#
#   IT FINDS WHAT A sed WOULD MISS — every capitalisation, file names, headings,
#   comments. This is the reason the tool exists.
#
#   IT LEAVES ALONE WHAT A sed WOULD CORRUPT — the longer word that merely
#   contains the name, and the kind a rule said `never` about. A tool that
#   renames 99% correctly is worse than one that fails, so these matter more
#   than the half above.
#
#   IT NEVER DECIDES BY OMISSION — an unanswered kind blocks the run, and a
#   narrowing glob's remainder comes back as its own question instead of
#   quietly counting as "leave it".
#
#   IT REFUSES MALFORMED RULES — an unknown field, a scope that contradicts its
#   question, a regex whose stated count is wrong, a chained pair. Each of these
#   is a case where guessing would be worse than stopping.

set -uo pipefail

# An optional filter: only assertions whose label contains it are counted, so a
# mutation pass can require ONE named check to go red instead of "the suite went
# red somewhere". Fixtures still run — the filter selects what is ASSERTED.
FILTER="${1:-}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
S="${RENAME_ACROSS:-$HERE/rename-across.sh}"
[ -f "$S" ] || { echo "no script at $S"; exit 1; }

R="$(mktemp -d)"
trap 'rm -rf "$R"' EXIT

pass=0; fail=0
selected() { [ -z "$FILTER" ] && return 0
             printf '%s' "$1" | grep -qF -- "$FILTER"; }
ck() { selected "$1" || return 0
       if [ "$2" = "$3" ]; then echo "  PASS  $1"; pass=$((pass+1));
       else echo "  FAIL  $1 (got '$2' want '$3')"; fail=$((fail+1)); fi; }
ckin() { selected "$1" || return 0
         if printf '%s' "$2" | grep -qF -- "$3"; then echo "  PASS  $1"; pass=$((pass+1));
         else echo "  FAIL  $1 (output lacks '$3')"; fail=$((fail+1)); fi; }

# fixture <name> — a fresh copy of the nasty cases, plus its own work dir.
# Returns via $F (folder) and $W (work dir).
fixture() {
  F="$R/$1/proj"; W="$R/$1/work"
  rm -rf "$R/$1"; mkdir -p "$F/src" "$F/docs" "$F/old" "$W"

  # Every capitalisation of one name, and one longer word that contains it.
  cat > "$F/src/hash.h" <<'EOF'
// FastHashStr — the string-keyed table.
struct FastHashStr { int n; };
struct FastHashStrBucket { int n; };
void make_fast_hash_str(void);
#define FAST_HASH_STR_MAX 64
EOF
  cat > "$F/docs/containers.md" <<'EOF'
# FastHashStr

FastHashStr is the string-keyed variant.
See fast-hash-str in the index.
EOF
  # History that must NOT be rewritten, in the same spelling as a real one.
  cat > "$F/old/notes.md" <<'EOF'
In 2019 FastHashStr was added.
EOF
  # A file whose NAME carries the word.
  echo "nothing here" > "$F/src/fast_hash_str.c"
  printf 'FastHashStr\t' > "$F/pairs.txt"
  printf 'FastHashMap\n' >> "$F/pairs.txt"
  PAIRS="$F/pairs.txt"
}

run() { "$S" --folder "$F" --pairs "$PAIRS" --work "$W" --quiet "$@" 2>&1; }
rc()  { run "$@" >/dev/null 2>&1; echo $?; }

# answer <Qn> <action> [extra line...] — append a rule block.
answer() { local q="$1" a="$2"; shift 2
  printf '[%s] action: %s\n' "$q" "$a" >> "$W/rules.txt"
  local l; for l in "$@"; do printf '     %s\n' "$l" >> "$W/rules.txt"; done
}

# answer_all <action> — answer every currently open question the same way.
answer_all() { local q
  for q in $(grep -oE '^\[Q[0-9]+\]' "$W/questions.txt" | tr -d '[]'); do
    answer "$q" "$1"
  done
}

# settle <action> — answer, re-run, answer the new questions, until the script
# stops asking. Echoes the exit code of the run that finally applied. Bounded,
# so a script that never converges fails the suite instead of hanging it.
settle() {
  local i r
  for i in 1 2 3 4 5 6 7 8; do
    answer_all "$1"
    run >/dev/null 2>&1; r=$?
    [ "$r" = "10" ] || { echo "$r"; return; }
  done
  echo "did-not-converge"
}

echo "== round one asks, and changes nothing =="
fixture ask
out="$(run)"; r=$?
ck "exit 10 means questions are waiting"   "$r" 10
ck "nothing was edited"                    "$(grep -c FastHashStr "$F/src/hash.h")" 3
ck "no backup was taken yet"               "$([ -d "$W/backup" ] && echo yes || echo no)" no
ckin "it asks about the .h code hits"      "$(cat "$W/questions.txt")" "in .h files"
ckin "it asks about the markdown heading"  "$(cat "$W/questions.txt")" "in heading"
ckin "it asks about the file name"         "$(cat "$W/questions.txt")" "the name of a file"
ckin "it separates the longer word"        "$(cat "$W/questions.txt")" "substring"

echo
echo "== it finds every capitalisation from ONE pair =="
qs="$(cat "$W/questions.txt")"
ckin "the PascalCase spelling"  "$qs" "FastHashStr"
ckin "the snake_case spelling"  "$qs" "fast_hash_str"
ckin "the MACRO_CASE spelling"  "$qs" "FAST_HASH_STR"
ckin "the kebab-case spelling"  "$qs" "fast-hash-str"

echo
echo "== an unanswered kind blocks the run: never decided by omission =="
fixture partial
run >/dev/null
first="$(grep -oE '^\[Q[0-9]+\]' "$W/questions.txt" | head -1 | tr -d '[]')"
answer "$first" replace
ck "still exit 10 with one kind answered"  "$(rc)" 10
ckin "the remaining kinds are re-asked"    "$(cat "$W/questions.txt")" "need a decision"

echo
echo "== answer everything: it applies, and the residue pass is clean =="
fixture apply
run >/dev/null
ck "exit 0"                                 "$(settle replace)" 0
ck "the code hit is renamed"                "$(grep -c 'struct FastHashMap {' "$F/src/hash.h")" 1
ck "the snake_case hit is renamed"          "$(grep -c 'make_fast_hash_map' "$F/src/hash.h")" 1
ck "the MACRO_CASE hit is renamed"          "$(grep -c 'FAST_HASH_MAP_MAX' "$F/src/hash.h")" 1
ck "the heading is renamed"                 "$(grep -c '^# FastHashMap' "$F/docs/containers.md")" 1
ck "the kebab hit is renamed"               "$(grep -c 'fast-hash-map' "$F/docs/containers.md")" 1
ck "the FILE is renamed"                    "$([ -f "$F/src/fast_hash_map.c" ] && echo yes || echo no)" yes
ck "a manifest was written"                 "$([ -s "$W/manifest.txt" ] && echo yes || echo no)" yes
ck "the manifest names the deciding rule"   "$(grep -c 'decided-by' "$W/manifest.txt")" 1
ck "a backup was taken"                     "$([ -d "$W/backup" ] && echo yes || echo no)" yes
ck "the backup holds the ORIGINAL"          "$(grep -c FastHashStr "$W/backup/src/hash.h")" 3

echo
echo '== a never rule is honoured, and its survivors pass the residue pass =='
fixture never
run >/dev/null
# Say never to the substring kind (FastHashStrBucket) and replace the rest.
answer_by_kind() { local q
  for q in $(grep -oE '^\[Q[0-9]+\]' "$W/questions.txt" | tr -d '[]'); do
    if grep -A2 "^\[$q\]" "$W/questions.txt" | grep -q substring
      then answer "$q" never
      else answer "$q" replace
    fi
  done
}
settle_by_kind() { local i r
  for i in 1 2 3 4 5 6 7 8; do
    answer_by_kind
    run >/dev/null 2>&1; r=$?
    [ "$r" = "10" ] || { echo "$r"; return; }
  done
  echo "did-not-converge"
}
ck "exit 0 with a never rule in play"       "$(settle_by_kind)" 0
ck "the longer word is UNTOUCHED"           "$(grep -c 'FastHashStrBucket' "$F/src/hash.h")" 1
ck "the plain name beside it is renamed"    "$(grep -c 'struct FastHashMap {' "$F/src/hash.h")" 1

echo
echo "== a narrowing glob's remainder comes back as its own question =="
fixture glob
run >/dev/null
# Answer the markdown text kind for docs only; old/notes.md must be re-asked.
# It must be the kind that spans BOTH files — the fixture also has a kebab-case
# text kind that lives only in containers.md, and narrowing that one leaves no
# remainder, so the test would prove nothing.
tq=""
for q in $(grep -oE '^\[Q[0-9]+\]' "$W/questions.txt" | tr -d '[]'); do
  if grep -A2 "^\[$q\]" "$W/questions.txt" \
     | grep -q 'in text, in .md files (aswritten'; then tq="$q"; fi
done
ck "there IS a markdown-text kind"          "$([ -n "$tq" ] && echo yes || echo no)" yes
answer "$tq" replace "glob: containers.md"
out="$(run)"
ckin "the remainder is asked again"         "$(cat "$W/questions.txt")" "narrowing glob"

echo
echo "== malformed rules are refused, not guessed at =="
fixture bad
run >/dev/null
q1="$(grep -oE '^\[Q[0-9]+\]' "$W/questions.txt" | head -1 | tr -d '[]')"
cp "$W/rules.txt" "$W/rules.bak"

printf '[%s] action: maybe\n' "$q1" > "$W/rules.txt"
ck "an action that is not replace/never"    "$(rc)" 1
printf '[%s] action: replace\n     flavour: vanilla\n' "$q1" > "$W/rules.txt"
out="$(run)"
ck "an unknown field"                       "$(rc)" 1
ckin "  and it names the field"             "$out" "flavour"
printf '[%s] action: replace\n     scope: heading\n' "$q1" > "$W/rules.txt"
out="$(run)"
ck "a scope contradicting its question"     "$(rc)" 1
ckin "  and it says so plainly"             "$out" "Answer the question that was asked"
printf '[%s] action: replace\n[%s] action: never\n' "$q1" "$q1" > "$W/rules.txt"
ck "the same question answered twice"       "$(rc)" 1
printf 'regex: Fast[A-Z][a-z]+\n     replacement: X\n     confirm-hits: 999\n' > "$W/rules.txt"
out="$(run)"
ck "a regex whose hit count is wrong"       "$(rc)" 1
ckin "  and it refuses to widen to fit"     "$out" "do not widen it to fit"
printf 'regex: Fast\n     replacement: X\n' > "$W/rules.txt"
ck "a regex with no confirm-hits"           "$(rc)" 1
: > "$W/rules.txt"

echo
echo "== bad input is refused before anything is scanned =="
fixture input
printf 'A -> B\nB -> C\n' > "$W/chain.txt"
PAIRS="$W/chain.txt"; out="$(run)"
ck "a chained pair"                         "$(rc)" 1
ckin "  and it says to split the run"       "$out" "Split this into two runs"
printf 'Same -> Same\n' > "$W/same.txt"; PAIRS="$W/same.txt"
ck "renaming a name to itself"              "$(rc)" 1
printf '# only a comment\n' > "$W/empty.txt"; PAIRS="$W/empty.txt"
ck "a pairs file with no pairs"             "$(rc)" 1
printf 'NoArrowHere\n' > "$W/noarrow.txt"; PAIRS="$W/noarrow.txt"
ck "a pairs line with no separator"         "$(rc)" 1

echo
echo "== a new name that CONTAINS the old one still passes the residue pass =="
# Map -> HashMap leaves "Map" inside every replacement. An unmasked residue pass
# would report a perfect run as a total failure.
fixture contains
rm -rf "$F/old" "$F/docs" "$F/src/fast_hash_str.c"
printf 'struct Map { int n; };\nMap *make(void);\n' > "$F/src/hash.h"
printf 'Map -> HashMap\n' > "$W/m.txt"; PAIRS="$W/m.txt"
run >/dev/null
ck "exit 0, not a false residue failure"    "$(settle replace)" 0
ck "the replacement happened once"          "$(grep -c 'struct HashMap {' "$F/src/hash.h")" 1
ck "and not twice"                          "$(grep -c 'HashHashMap' "$F/src/hash.h")" 0

echo
echo "== the residue pass FIRES when a covered name survives =="
fixture residue
rm -rf "$F/old" "$F/docs" "$F/src/fast_hash_str.c"
printf 'struct FastHashStr { int n; };\n' > "$F/src/hash.h"
printf 'FastHashStr lives here too.\n' > "$F/src/other.h"
run >/dev/null
answer_all replace
# Make one of the two files unwritable, so its rewrite silently does nothing
# and an occurrence a `replace` rule covers survives the apply.
chmod 444 "$F/src/other.h"
out="$(run)"; r=$?
chmod 644 "$F/src/other.h"
ck "exit 2, the DANGER code"                "$r" 2
ckin "  it says the run is not complete"    "$out" "RESIDUE PASS FAILED"
ckin "  it names the surviving file"         "$out" "other.h"
ckin "  it points at the backup"             "$out" "Restore it with"
ck "  the backup is there to restore from"  "$([ -f "$W/backup/src/other.h" ] && echo yes || echo no)" yes

echo
echo "== --dry-run writes the manifest and nothing else =="
fixture dry
run >/dev/null
# --dry-run never applies, so the questions never change: answer them once.
answer_all replace
ck "exit 0"                                 "$(rc --dry-run)" 0
ck "the manifest exists"                    "$([ -s "$W/manifest.txt" ] && echo yes || echo no)" yes
ck "the file is UNCHANGED"                  "$(grep -c FastHashStr "$F/src/hash.h")" 3
ck "no backup was taken"                    "$([ -d "$W/backup" ] && echo yes || echo no)" no

echo
echo "== a name that appears nowhere is reported, not silently 'done' =="
fixture absent
printf 'NotInThisFolder -> Something\n' > "$W/n.txt"; PAIRS="$W/n.txt"
out="$("$S" --folder "$F" --pairs "$PAIRS" --work "$W" 2>&1)"
ck "exit 0"                                 "$?" 0
ckin "  and it says so rather than 'done'"  "$out" "Nothing to rename"

echo
echo "== two pairs covering the same text are refused, before any write =="
# `Map -> Dict` and `MapKey -> DictKey` both cover `MapKey`. Approving both
# would splice one replacement into the middle of the other.
fixture overlap
rm -rf "$F/old" "$F/docs" "$F/src/fast_hash_str.c"
printf 'struct MapKey { int n; };\n' > "$F/src/hash.h"
printf 'Map -> Dict\nMapKey -> DictKey\n' > "$W/two.txt"; PAIRS="$W/two.txt"
run >/dev/null
answer_all replace
out="$(run)"; r=$?
ck "exit 1, a setup refusal not a DANGER"   "$r" 1
ckin "  it says nothing was written"        "$out" "Nothing has been written"
ckin "  it names the colliding text"        "$out" "overlaps"
ck "  and the file is untouched"            "$(grep -c 'struct MapKey' "$F/src/hash.h")" 1
ck "  and no backup was taken"              "$([ -d "$W/backup" ] && echo yes || echo no)" no

echo
echo "== the pairs file is not content, even sitting inside the folder =="
# The natural place to put it is beside the project, and it is a list of the old
# names by construction — so scanning it invents a kind per pair and rewrites
# the caller's own input underneath them.
fixture pairsfile
out="$(run)"
ckin "no kind comes from the pairs file"    "$(cat "$W/questions.txt")" "kind:"
ck "  and pairs.txt is not in the scan"     "$(grep -c 'pairs.txt' "$W/files.txt")" 0
settle replace >/dev/null
ck "  the pairs file still says the OLD name" "$(grep -c 'FastHashStr' "$PAIRS")" 1

echo
echo "== paths with spaces in them are scanned, not skipped =="
# This repo is full of them ("claude code", "documentations cheat sheets"), and
# a word-split file list would scan the wrong files or none.
fixture spaces
mkdir -p "$F/a folder with spaces"
printf 'FastHashStr lives here too.\n' > "$F/a folder with spaces/a file.md"
run >/dev/null
ckin "the spaced path is in the questions"  "$(cat "$W/questions.txt")" "a file.md"

echo
echo "  ---- $pass passed, $fail failed"
[ "$fail" -eq 0 ]
