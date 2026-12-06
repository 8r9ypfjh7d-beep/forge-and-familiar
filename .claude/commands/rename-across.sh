#!/usr/bin/env bash
#
# rename-across.sh — rename a list of names throughout a folder, asking a model
# once per KIND of occurrence instead of once per occurrence.
#
#   A rename is never one sed. The same name lives in code, in docs, in
#   comments, in file names and in headings, in every capitalisation, and
#   sometimes inside a longer word that must NOT change. By hand it misses
#   references; with a blind find-and-replace it corrupts the ones it should
#   have left alone. Neither failure is visible until later.
#
# THE DIVISION OF LABOUR, WHICH IS THE WHOLE DESIGN
#
# This script is the mechanical half. It finds every occurrence, groups them
# into KINDS by facts it can measure — which name, which capitalisation style,
# whether the hit is a whole word or buried inside a longer one, whether it sits
# in a heading, a comment, ordinary prose, code, or a file name — and then STOPS
# and asks. It never decides whether a hit means the thing you are renaming. It
# never calls a model; it writes questions to a file and exits.
#
# The model is the judging half, and it answers per KIND. One answer — "this
# shape, replace it" or "this shape, never touch it" — retires every remaining
# hit of that shape. That is what makes this affordable: four hundred hits
# typically cost a handful of questions.
#
# THE ROUND LOOP
#
#   1. run this script   -> it writes <work>/questions.txt and exits 10
#   2. the agent appends answers to <work>/rules.txt
#   3. run it again      -> it applies what the rules now cover and asks about
#                           whatever is left
#   4. when nothing is left to ask, it applies and exits 0
#
# Exit 10 is the normal "your turn" code, not an error. Only 1 and 2 are bad.
#
# A RULE MAY NARROW, AND THE REMAINDER IS ASKED AS ITS OWN QUESTION
#
# `glob:` narrows a rule to the files it matches. The hits it leaves behind are
# NOT thereby decided: they become a kind of their own with their own question
# number, so the first rule keeps meaning exactly what it said and nothing is
# ever decided by omission. That matters because one kind routinely holds two
# right answers — the same word in `docs/` is a real reference and in
# `old/notes.md` is history that must not change.
#
# WHAT IT REFUSES
#
# Nothing about WHERE it runs. It is handed a folder and that folder is the
# whole world for the run — no git check, no project-boundary check, no "is this
# one project" guard. A guard there would be this script making a judgement
# call, which is the other half's job, and the caller is responsible for
# pointing it at the right folder.
#
# It does refuse MALFORMED INPUT, which is a different thing:
#   - an unknown field in a rule (a typo silently dropped reads as a decision
#     that was made and was not);
#   - a rule whose scope or cases contradict the kind it answers (it answered a
#     different question than the one asked, and guessing which it meant is
#     exactly the judgement this script must not make);
#   - a regex whose stated hit count is wrong;
#   - a pairs file that renames A to B while also renaming B, because the result
#     would depend on which ran first;
#   - two approved replacements covering the SAME text, which is what two pairs
#     like `Map -> Dict` and `MapKey -> DictKey` produce. Splicing one into the
#     middle of the other gives nonsense rather than a rename, so it stops
#     before writing anything.
#
# THE SAFETY NET, ALL THREE LAYERS
#
#   - it copies the whole folder aside before writing anything, so a wrong run
#     is undoable even with no git anywhere near it;
#   - it writes a manifest first: every change, and the rule that decided it;
#   - after applying it scans AGAIN and re-runs the very same classifier. Every
#     surviving hit must land on a rule that said `never`. A hit that a
#     `replace` rule covers and that is still there, or a hit no rule covers at
#     all, fails the run loudly — because a rename that is 99% correct is the
#     expensive kind of wrong.
#
# USAGE
#
#   rename-across.sh --folder <dir> --pairs <file> --work <dir>
#                    [--exclude <glob>]... [--dry-run] [--quiet]
#
#   --folder   the folder to rename throughout. Everything under it is in scope.
#   --pairs    old -> new, one per line. Separator may be a tab, `->` or `→`.
#              Blank lines and lines starting with # are ignored.
#   --work     scratch dir for this run: questions.txt, rules.txt, the manifest
#              and the backup. Created if absent. Reused across rounds — the
#              question numbers only stay stable because this dir persists.
#   --exclude  skip paths containing this substring (repeatable). `.git`, binary
#              files and the work dir are always skipped; nothing else is.
#   --dry-run  write the manifest and stop. No backup, no edits.
#   --quiet    suppress the progress lines; exit codes and files unchanged.
#
# EXIT STATUS
#   0   done: everything applied and every survivor accounted for
#   10  questions are waiting in <work>/questions.txt — answer them and re-run
#   1   setup or input error, nothing was written
#   2   DANGER: edits were applied and the residue pass did NOT account for them
#       all. The backup path is printed. Restore it; do not commit.
#
# This script NEVER runs git, except to read a commit sha for the manifest.
# Restoring means copying the backup back.

set -uo pipefail

die() { printf '\nrename-across: %s\n' "$*" >&2; exit 1; }

FOLDER=""; PAIRS=""; WORK=""; DRY_RUN=0; QUIET=0
EXCLUDES=()

while [ $# -gt 0 ]; do
  case "$1" in
    --folder)  FOLDER="${2:-}"; shift 2 ;;
    --pairs)   PAIRS="${2:-}";  shift 2 ;;
    --work)    WORK="${2:-}";   shift 2 ;;
    --exclude) EXCLUDES+=("${2:-}"); shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --quiet)   QUIET=1; shift ;;
    -h|--help) sed -n '2,104p' "$0"; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -n "$FOLDER" ] || die "--folder is required"
[ -n "$PAIRS" ]  || die "--pairs is required"
[ -n "$WORK" ]   || die "--work is required"
[ -d "$FOLDER" ] || die "no such folder: $FOLDER"
[ -f "$PAIRS" ]  || die "no such pairs file: $PAIRS"
PAIRS="$(cd "$(dirname "$PAIRS")" && pwd)/$(basename "$PAIRS")"

FOLDER="$(cd "$FOLDER" && pwd)"
mkdir -p "$WORK" || die "could not create work dir: $WORK"
WORK="$(cd "$WORK" && pwd)"

KINDS="$WORK/kinds.txt"          # Qn <tab> kindkey, append-only, stable across rounds
QUESTIONS="$WORK/questions.txt"  # this round's open questions, rewritten each round
QLOG="$WORK/questions-log.txt"   # every round's questions, appended
RULES="$WORK/rules.txt"          # written BY the model, read here
VARIANTS="$WORK/variants.tsv"    # every capitalisation of every pair
FILELIST="$WORK/files.txt"
HITS="$WORK/hits.tsv"            # the scan, before applying
HITS2="$WORK/hits-after.tsv"     # the scan, after applying
DECISIONS="$WORK/decisions.tsv"  # the rules, flattened for the classifier
APPROVED="$WORK/approved.tsv"    # hits a rule said to replace
KEPT="$WORK/kept.tsv"            # hits a rule said never to touch
OPENHITS="$WORK/open-hits.tsv"   # hits no rule covers yet, keyed by kind
MANIFEST="$WORK/manifest.txt"
BACKUP="$WORK/backup"            # the copy taken before any edit
ROUNDF="$WORK/round"

touch "$KINDS" "$RULES" || die "work dir is not writable: $WORK"

say() { [ "$QUIET" -eq 1 ] || printf '%s\n' "$*"; }

# ===========================================================================
# 1. The pairs, and every capitalisation of them
# ===========================================================================
#
# A name is split into lowercase words — on _ - . space and at camel-case
# boundaries — and re-rendered in each style. The OLD name is searched in a
# style and the NEW name is written back IN THAT SAME STYLE, which is the only
# way one pair can fix `fast_hash_str`, `FastHashStr` and `FAST_HASH_STR` in one
# run without the caller enumerating them.
#
# `HTTPServer` splits as `http server`, not `h t t p server`: an upper run
# followed by an upper-lower pair breaks before the last capital.

words_of() {
  printf '%s' "$1" | sed -E '
    s/[_.[:space:]-]+/ /g
    s/([[:upper:]]+)([[:upper:]][[:lower:]])/\1 \2/g
    s/([[:lower:][:digit:]])([[:upper:]])/\1 \2/g
  ' | tr '[:upper:]' '[:lower:]' | tr -s ' ' | sed -E 's/^ //; s/ $//'
}

render() { # render <style> <space-separated lowercase words>
  case "$1" in
    snake)  printf '%s' "$2" | tr ' ' '_' ;;
    kebab)  printf '%s' "$2" | tr ' ' '-' ;;
    upper)  printf '%s' "$2" | tr ' ' '_' | tr '[:lower:]' '[:upper:]' ;;
    pascal) printf '%s' "$2" | sed -E 's/(^| )([a-z0-9])/\U\2/g' ;;
    camel)  printf '%s' "$2" | sed -E 's/ ([a-z0-9])/\U\1/g' ;;
    title)  printf '%s' "$2" | sed -E 's/(^| )([a-z0-9])/\1\U\2/g' ;;
    flat)   printf '%s' "$2" | tr -d ' ' ;;
  esac
}

: > "$VARIANTS"
declare -a PAIR_OLD=() PAIR_NEW=()

while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"
  case "$line" in ''|'#'*) continue ;; esac
  # A tab, an ASCII arrow or a unicode arrow. The arrows are what a human
  # writes; the tab is what this project's other model-written files use.
  if [[ "$line" == *$'\t'* ]];  then old="${line%%$'\t'*}"; new="${line#*$'\t'}"
  elif [[ "$line" == *"->"* ]]; then old="${line%%->*}";    new="${line#*->}"
  elif [[ "$line" == *"→"* ]];  then old="${line%%→*}";     new="${line#*→}"
  else die "pairs line is not <old> -> <new>: $line"
  fi
  old="$(printf '%s' "$old" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
  new="$(printf '%s' "$new" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
  [ -n "$old" ] && [ -n "$new" ] || die "pairs line has an empty side: $line"
  [ "$old" != "$new" ] || die "pairs line renames a name to itself: $line"
  PAIR_OLD+=("$old"); PAIR_NEW+=("$new")
done < "$PAIRS"

[ "${#PAIR_OLD[@]}" -gt 0 ] || die "the pairs file has no pairs in it"

# A CHAINED PAIR IS REFUSED. If one pair renames A to B while another renames B
# to something else, the outcome depends on which ran first, so there is no
# correct answer to produce — and the residue pass would later report the chain
# as a missed reference, which is a confusing way to learn about a bad input.
for i in "${!PAIR_OLD[@]}"; do
  for j in "${!PAIR_OLD[@]}"; do
    [ "$i" = "$j" ] && continue
    if [ "${PAIR_NEW[$i]}" = "${PAIR_OLD[$j]}" ]; then
      die "chained pairs: '${PAIR_OLD[$i]}' -> '${PAIR_NEW[$i]}', and '${PAIR_OLD[$j]}' is itself renamed. Split this into two runs."
    fi
  done
done

for i in "${!PAIR_OLD[@]}"; do
  ow="$(words_of "${PAIR_OLD[$i]}")"
  nw="$(words_of "${PAIR_NEW[$i]}")"
  seen=""
  # The name AS WRITTEN comes first, so a name whose own spelling is not one of
  # the styles below is still searched for.
  for style in aswritten pascal camel snake kebab upper title flat; do
    if [ "$style" = aswritten ]; then
      o="${PAIR_OLD[$i]}"; n="${PAIR_NEW[$i]}"
    else
      o="$(render "$style" "$ow")"; n="$(render "$style" "$nw")"
    fi
    [ -n "$o" ] && [ -n "$n" ] || continue
    case " $seen " in *" $o "*) continue ;; esac
    seen="$seen $o"
    printf '%s\t%s\t%s\t%s\n' "$o" "$n" "$style" "$((i + 1))" >> "$VARIANTS"
  done
done

say "rename-across: ${#PAIR_OLD[@]} pair(s), $(wc -l < "$VARIANTS") capitalisation variant(s)"
say "  folder  $FOLDER"
say "  work    $WORK"

# ===========================================================================
# 2. The scan — one function, used before AND after applying
# ===========================================================================
#
# The residue pass must classify a surviving hit EXACTLY as the first pass
# classified it, or a rule that said `never` about one kind silently excuses a
# hit of another. Both passes therefore run this same function, and then the
# same classifier below it.
#
# .git is skipped because it is not content, binary files because a byte-offset
# rewrite of one is corruption rather than a rename, and the work dir because
# the manifest and the backup are full of the old names by construction.
# Nothing else is skipped unless the caller says so with --exclude.
#
# Emitted per hit, tab separated:
#   1 file  2 line  3 col  4 len  5 style  6 boundary  7 place  8 matched
#   9 replacement  10 ext
#
# `boundary` is `whole-word` when neither neighbouring character is a word
# character, and `substring` when the hit is buried in a longer word. That one
# distinction separates "rename FastHashStr" from "do not touch
# FastHashStrBucket", and it is measured, never guessed.
#
# `place` is `heading` (a markdown `#` line), `comment` (the line's first
# non-space is a comment marker), `text` (prose file), or `code`. These are the
# only semantic-looking calls made here, and all four are decided by the shape
# of the line, not by what it means.

build_filelist() {
  : > "$FILELIST"
  local find_args=( "$FOLDER" -type f -not -path '*/.git/*' )
  case "$WORK" in "$FOLDER"/*) find_args+=( -not -path "$WORK/*" ) ;; esac
  # The pairs file is not content. It is a list of the old names by
  # construction, so scanning it invents a kind for every pair and — when it
  # sits inside the folder being renamed, which is the natural place to put
  # it — rewrites the caller's own input underneath them.
  case "$PAIRS" in "$FOLDER"/*) find_args+=( -not -path "$PAIRS" ) ;; esac
  local g
  for g in "${EXCLUDES[@]+"${EXCLUDES[@]}"}"; do
    find_args+=( -not -path "*$g*" )
  done
  local f
  while IFS= read -r f; do
    # grep -I prints nothing for a binary file: the cheapest portable way to
    # ask "is this text?".
    if grep -Iq . "$f" 2>/dev/null; then printf '%s\n' "$f" >> "$FILELIST"; fi
  done < <(find "${find_args[@]}" 2>/dev/null | sort)
}

# scan_into <outfile> [mask]
#
# `mask` blanks every occurrence of the NEW names before looking for the old
# ones, and the residue pass passes it. It exists for the rename whose new name
# CONTAINS its old one — `Map` -> `HashMap`, `Hash` -> `FastHash`. Every
# successful replacement of that shape leaves the old name sitting inside the
# new one, so an unmasked residue pass would report a perfect run as a total
# failure. Masking is length-preserving, so columns stay honest.
scan_into() {
  local out="$1" mask="${2:-}"
  : > "$out"
  [ -s "$FILELIST" ] || return 0

  # The file list is passed NUL-delimited. This repo is full of paths with
  # spaces in them ("claude code", "documentations cheat sheets"), and a
  # word-split list would scan the wrong files or none at all.
  tr '\n' '\0' < "$FILELIST" | xargs -0 awk -v varfile="$VARIANTS" -v mask="$mask" '
    function isword(c) { return c ~ /^[A-Za-z0-9_]$/ }
    function extof(path) {
      b = path; sub(/.*\//, "", b)
      if (b ~ /\./) { e = b; sub(/.*\./, "", e); return e }
      return "-"
    }
    function blank(len,  s) { s = ""; while (length(s) < len) s = s "\001"; return s }
    BEGIN {
      n = 0
      while ((getline l < varfile) > 0) {
        split(l, a, "\t"); n++; vo[n] = a[1]; vn[n] = a[2]; vs[n] = a[3]
      }
      close(varfile)
    }
    FNR == 1 {
      ext = extof(FILENAME)
      prose = (ext == "md" || ext == "txt" || ext == "rst" || ext == "-")
    }
    {
      line = $0
      if (mask != "") {
        for (i = 1; i <= n; i++) {
          while ((p = index(line, vn[i])) > 0)
            line = substr(line, 1, p - 1) blank(length(vn[i])) \
                   substr(line, p + length(vn[i]))
        }
      }
      place = prose ? "text" : "code"
      stripped = line; sub(/^[ \t]+/, "", stripped)
      if (prose && stripped ~ /^#+ /) place = "heading"
      else if (stripped ~ /^(#|\/\/|\/\*|\*|--|;|%)/) place = "comment"

      for (i = 1; i <= n; i++) {
        start = 1
        while (1) {
          p = index(substr(line, start), vo[i])
          if (p == 0) break
          col = start + p - 1
          before = (col > 1) ? substr(line, col - 1, 1) : ""
          after  = substr(line, col + length(vo[i]), 1)
          bound = (isword(before) || isword(after)) ? "substring" : "whole-word"
          printf "%s\t%d\t%d\t%d\t%s\t%s\t%s\t%s\t%s\t%s\n", \
            FILENAME, FNR, col, length(vo[i]), vs[i], bound, place, \
            vo[i], vn[i], ext
          start = col + length(vo[i])
        }
      }
    }
  ' >> "$out"

  # The same scan over PATHS. A file called fast_hash_str.h is a reference like
  # any other, and missing it leaves the rename half done in the most visible
  # place there is. Line and column 0 mark a path hit.
  local f base o n style pid ext
  while IFS= read -r f; do
    base="$(basename "$f")"
    case "$base" in *.*) ext="${base##*.}" ;; *) ext="-" ;; esac
    while IFS=$'\t' read -r o n style pid; do
      [ -n "$mask" ] && case "$base" in *"$n"*) continue ;; esac
      case "$base" in
        *"$o"*) printf '%s\t0\t0\t%d\t%s\twhole-word\tfilename\t%s\t%s\t%s\n' \
                  "$f" "${#o}" "$style" "$o" "$n" "$ext" >> "$out" ;;
      esac
    done < "$VARIANTS"
  done < "$FILELIST"
}

# ===========================================================================
# 3. Read the rules
# ===========================================================================
#
#   [Q1] action: replace
#        scope: whole-word
#        glob: *.md
#
#   [Q2] action: never
#        # FastHashStrBucket is a different type
#
# Only the documented fields exist. `scope` and `cases` are confirmations, not
# redirections — see "What it refuses".

declare -A R_ACTION=() R_GLOB=() R_CHECK=()
RULE_N=0
declare -a RX_PAT=() RX_REP=() RX_COUNT=()

cur=""
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"
  trimmed="$(printf '%s' "$line" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
  case "$trimmed" in ''|'#'*) continue ;; esac

  # A block may open with [Qn] and carry its first field on the same line.
  if [[ "$trimmed" =~ ^\[Q[0-9]+\] ]]; then
    cur="$(printf '%s' "$trimmed" | sed -E 's/^\[(Q[0-9]+)\].*/\1/')"
    trimmed="$(printf '%s' "$trimmed" | sed -E 's/^\[Q[0-9]+\][[:space:]]*//')"
    [ -n "$trimmed" ] || continue
  fi

  [[ "$trimmed" == *:* ]] || die "rules: '$trimmed' is not a <field>: <value> line"
  key="${trimmed%%:*}"
  val="$(printf '%s' "${trimmed#*:}" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"

  case "$key" in
    action)
      [ -n "$cur" ] || die "rules: 'action: $val' belongs to no [Qn] block"
      case "$val" in replace|never) ;; *)
        die "rules: $cur action must be 'replace' or 'never', not '$val'" ;; esac
      [ -z "${R_ACTION[$cur]:-}" ] || die "rules: $cur is answered twice — decide once, in one block"
      R_ACTION["$cur"]="$val"; RULE_N=$((RULE_N + 1)) ;;
    scope|cases)
      [ -n "$cur" ] || die "rules: '$key: $val' belongs to no [Qn] block"
      R_CHECK["$cur"]="${R_CHECK[$cur]:-}$key=$val;" ;;
    glob)
      [ -n "$cur" ] || die "rules: 'glob: $val' belongs to no [Qn] block"
      R_GLOB["$cur"]="$val" ;;
    regex)
      RX_PAT+=("$val"); RX_REP+=(""); RX_COUNT+=("-1"); cur="" ;;
    replacement)
      [ "${#RX_PAT[@]}" -gt 0 ] || die "rules: 'replacement:' with no 'regex:' before it"
      RX_REP[$(( ${#RX_PAT[@]} - 1 ))]="$val" ;;
    confirm-hits)
      [ "${#RX_PAT[@]}" -gt 0 ] || die "rules: 'confirm-hits:' with no 'regex:' before it"
      RX_COUNT[$(( ${#RX_PAT[@]} - 1 ))]="$val" ;;
    *)
      die "rules: unknown field '$key' (legal: action, scope, cases, glob, regex, replacement, confirm-hits)" ;;
  esac
done < "$RULES"

build_filelist
scan_into "$HITS"

say "  files   $(wc -l < "$FILELIST") text file(s) in scope"
HIT_N=$(wc -l < "$HITS")
say "  hits    $HIT_N occurrence(s)"

if [ "$HIT_N" -eq 0 ]; then
  say ""
  say "Nothing to rename: not one of these names appears in that folder."
  say "Check the spelling and the folder before concluding the work is done."
  exit 0
fi

# The regex escape hatch is deliberately the most awkward thing in the file. A
# subtly wrong regex silently widens the blast radius of the one operation that
# exists to stay narrow, so writing one is not enough: the rule must also state
# how many hits it expects, and the count must match what is really there. Being
# wrong about the number is how you find out you were wrong about the pattern,
# before anything is written.
for i in "${!RX_PAT[@]}"; do
  [ -n "${RX_REP[$i]}" ] || die "rules: regex '${RX_PAT[$i]}' has no 'replacement:'"
  [ "${RX_COUNT[$i]}" != "-1" ] || die "rules: regex '${RX_PAT[$i]}' has no 'confirm-hits:' — a regex must state its own hit count"
  actual=$(tr '\n' '\0' < "$FILELIST" | xargs -0 grep -hoE -- "${RX_PAT[$i]}" 2>/dev/null | wc -l)
  [ "$actual" = "${RX_COUNT[$i]}" ] || die "rules: regex '${RX_PAT[$i]}' says confirm-hits: ${RX_COUNT[$i]} but matches $actual. The pattern is not what you think it is; do not widen it to fit."
done

# ===========================================================================
# 4. Kind keys, question numbers, and the confirmations
# ===========================================================================

# A kind key is passed through the ENVIRONMENT, never through `awk -v`. awk
# processes escape sequences in a -v assignment, so a key carrying a glob
# arrived with its backslashes eaten and matched nothing — which printed a
# question with no number and a count of zero.
q_of() { RA_K="$1" awk -F'\t' '$2 == ENVIRON["RA_K"] { print $1; exit }' "$KINDS"; }

register_kind() { # kindkey -> its Qn, creating one if new
  local q; q="$(q_of "$1")"
  if [ -z "$q" ]; then
    q="Q$(( $(wc -l < "$KINDS") + 1 ))"
    printf '%s\t%s\n' "$q" "$1" >> "$KINDS"
  fi
  printf '%s' "$q"
}

# A glob becomes an anchored regex so the classifier can apply it in awk. The
# derived kind key for a glob's remainder is built from this regex, so the same
# glob always produces the same remainder kind across rounds.
glob_rx() {
  printf '^%s$' "$(printf '%s' "$1" | sed -E 's/[.[\(\)\{\}\+\^\$\|]/\\&/g; s/\*/.*/g; s/\?/./g')"
}

# check_confirmations dies when a rule's scope/cases contradict its kind.
check_confirmations() { # <q> <kindkey>
  local q="$1" k="$2" chk="${R_CHECK[$1]:-}"
  [ -n "$chk" ] || return 0
  local k_match k_style k_bound k_place k_ext want ok=0
  IFS='|' read -r k_match k_style k_bound k_place k_ext _ <<< "$k"
  want="$(printf '%s' "$chk" | sed -nE 's/.*scope=([^;]*);.*/\1/p')"
  if [ -n "$want" ]; then
    case "$want" in
      any) ok=1 ;;
      whole-word) [ "$k_bound" = whole-word ] && ok=1 ;;
      substring)  [ "$k_bound" = substring ]  && ok=1 ;;
      identifier) [ "$k_bound" = whole-word ] && [ "$k_place" = code ] && ok=1 ;;
      heading|comment|filename) [ "$k_place" = "$want" ] && ok=1 ;;
      *) die "rules: $q scope '$want' is not one of identifier, whole-word, substring, heading, comment, filename, any" ;;
    esac
    [ "$ok" -eq 1 ] || die "rules: $q says scope '$want' but that question is about $k_bound in $k_place. Answer the question that was asked."
  fi
  want="$(printf '%s' "$chk" | sed -nE 's/.*cases=([^;]*);.*/\1/p')"
  if [ -n "$want" ]; then
    case " $want " in *" $k_style "*) ;; *)
      die "rules: $q says cases '$want' but that question is about the $k_style spelling." ;; esac
  fi
}

# ===========================================================================
# 5. Classify — one awk pass over the hits
# ===========================================================================
#
# Every hit resolves to exactly one of three outcomes: replace it, keep it, or
# nobody has said yet. A hit whose rule carries a glob it does not match does
# NOT fall through to "keep" — it moves to the glob's remainder kind, which is
# its own question. Decided by omission is the one outcome this tool must never
# produce.

classify() { # classify <hitsfile>
  : > "$APPROVED"; : > "$KEPT"; : > "$OPENHITS"

  # Flatten the rules for awk: every known kind, its action, its glob regex.
  : > "$DECISIONS"
  while IFS=$'\t' read -r q k; do
    check_confirmations "$q" "$k"
    local act="${R_ACTION[$q]:-}"
    [ -n "$act" ] || continue
    local g="${R_GLOB[$q]:-}"
    printf '%s\t%s\t%s\t%s\t%s\n' "$k" "$act" \
      "$([ -n "$g" ] && glob_rx "$g" || printf -- '-')" "$q" "${g:--}" >> "$DECISIONS"
  done < "$KINDS"

  awk -F'\t' -v dec="$DECISIONS" -v appr="$APPROVED" -v kept="$KEPT" -v open="$OPENHITS" '
    BEGIN {
      while ((getline l < dec) > 0) {
        split(l, a, "\t")
        ACT[a[1]] = a[2]; GRX[a[1]] = a[3]; QID[a[1]] = a[4]; RAW[a[1]] = a[5]
      }
      close(dec)
    }
    {
      key = $8 "|" $5 "|" $6 "|" $7 "|" $10
      for (hop = 0; hop < 8; hop++) {
        if (!(key in ACT)) { print key "\t" $0 > open; next }
        if (GRX[key] != "-") {
          bn = $1; sub(/.*\//, "", bn)
          if (bn !~ GRX[key]) { key = key "|!" RAW[key]; continue }
        }
        if (ACT[key] == "replace") print $0 "\t" QID[key] > appr
        else print $0 "\t" QID[key] > kept
        next
      }
      # Eight narrowings deep is a rule set nobody can reason about.
      print key "\t" $0 > open
    }
  ' "$1"
}

classify "$HITS"

# Newly-seen kinds — including a glob remainder — get their number now.
if [ -s "$OPENHITS" ]; then
  while IFS= read -r k; do register_kind "$k" > /dev/null; done \
    < <(cut -d$'\t' -f1 "$OPENHITS" | sort -u)
fi

covered_n=$(wc -l < "$APPROVED")
never_n=$(wc -l < "$KEPT")

# ===========================================================================
# 6. Still open? Write the questions and hand back.
# ===========================================================================

if [ -s "$OPENHITS" ]; then
  ROUND=$(( $(cat "$ROUNDF" 2>/dev/null || echo 0) + 1 ))
  printf '%s' "$ROUND" > "$ROUNDF"
  OPENKEYS="$WORK/open-kinds.txt"
  cut -d$'\t' -f1 "$OPENHITS" | sort -u > "$OPENKEYS"
  {
    printf '# round %d — %d kind(s) need a decision\n#\n' "$ROUND" "$(wc -l < "$OPENKEYS")"
    printf '# Answer each block in %s. One rule per [Qn]:\n' "$RULES"
    printf '#     [Qn] action: replace      (or: never)\n'
    printf '#          glob: *.md           (optional — narrows to those files.\n'
    printf '#                                The hits it leaves are NOT decided:\n'
    printf '#                                they come back as their own question.)\n'
    printf '# A rule covers EVERY hit of that kind, in this round and later ones.\n\n'
    while IFS= read -r k; do
      q="$(q_of "$k")"
      base="${k%%|!*}"
      IFS='|' read -r k_match k_style k_bound k_place k_ext _ <<< "$base"
      repl="$(awk -F'\t' -v m="$k_match" '$8 == m { print $9; exit }' "$HITS")"
      printf '[%s] pair: %s -> %s\n' "$q" "$k_match" "$repl"
      if [ "$k_ext" = "-" ]; then where="files with no extension"
      else where=".$k_ext files"; fi
      if [ "$k_place" = filename ]; then
        printf '     kind: the name of a file (%s)\n' "$where"
      else
        printf '     kind: %s, in %s, in %s (%s spelling)\n' \
          "$k_bound" "$k_place" "$where" "$k_style"
      fi
      [ "$k" != "$base" ] && printf '     NOTE: what a narrowing glob on an earlier rule left behind.\n'
      RA_K="$k" awk -F'\t' -v root="$FOLDER/" '
        $1 == ENVIRON["RA_K"] { c++; if (c <= 3) { f = $2; sub(root, "", f); ex[c] = f ":" $3 } }
        END {
          printf "     hits: %d\n", c + 0
          for (i = 1; i <= 3 && i <= c; i++) printf "     e.g. %s\n", ex[i]
        }' "$OPENHITS"
      printf '\n'
    done < "$OPENKEYS"
  } > "$QUESTIONS"
  cat "$QUESTIONS" >> "$QLOG"

  say ""
  say "$(wc -l < "$OPENKEYS") kind(s) need a decision — see $QUESTIONS"
  say "Answer them in $RULES and run this again. Nothing has been changed."
  exit 10
fi

# ===========================================================================
# 7. The manifest, written BEFORE anything is touched
# ===========================================================================

{
  printf '# rename-across manifest\n'
  printf '# folder: %s\n' "$FOLDER"
  printf '# date:   %s\n' "$(date -Is)"
  # If the folder happens to sit in a git repo, the sha makes the run revertible
  # by one command. If it does not, that is SAID rather than treated as a
  # problem — this script records, it never refuses.
  if sha="$(git -C "$FOLDER" rev-parse HEAD 2>/dev/null)"; then
    printf '# git:    %s\n' "$sha"
  else
    printf '# git:    NONE — this folder is not in a git repo, so the backup\n'
    printf '#         below is the only way back.\n'
  fi
  printf '# rules:  %d, covering %d replacement(s) and %d deliberate survivor(s)\n\n' \
    "$RULE_N" "$covered_n" "$never_n"
  printf '# file\tline\tcol\told\tnew\tdecided-by\n'
  sort -t$'\t' -k1,1 -k2,2n -k3,3n "$APPROVED" | awk -F'\t' -v root="$FOLDER/" \
    '{ f = $1; sub(root, "", f); printf "%s\t%s\t%s\t%s\t%s\t%s\n", f, $2, $3, $8, $9, $11 }'
} > "$MANIFEST"

# OVERLAPPING REPLACEMENTS ARE REFUSED, before anything is written.
#
# Two PAIRS in one run can cover the same text — `Map -> Dict` alongside
# `MapKey -> DictKey` makes `MapKey` both a whole-word hit of one pair and a
# substring hit of the other. If both are approved, the right-to-left splice
# writes one replacement into the middle of the other and the result is
# nonsense, not a rename. The residue pass would catch it afterwards; catching
# it HERE costs nothing and leaves the folder untouched.
overlap="$(sort -t$'\t' -k1,1 -k2,2n -k3,3n "$APPROVED" | awk -F'\t' '
  $2 == "0" { next }
  { if ($1 == pf && $2 == pl && $3 < pc + plen)
      printf "  %s:%s  %s (col %s) overlaps %s (col %s)\n", $1, $2, $8, $3, pm, pc
    pf = $1; pl = $2; pc = $3; plen = $4; pm = $8 }')"
if [ -n "$overlap" ]; then
  printf '\nrename-across: two approved replacements cover the same text.\n' >&2
  printf 'Nothing has been written. One of these kinds must be answered `never`,\n' >&2
  printf 'or the pairs split into separate runs:\n\n%s\n' "$overlap" >&2
  exit 1
fi

say ""
say "manifest: $MANIFEST  ($covered_n replacement(s), $never_n kept on purpose)"

if [ "$DRY_RUN" -eq 1 ]; then
  say "dry run — nothing written."
  exit 0
fi
if [ "$covered_n" -eq 0 ]; then
  say "Every kind was answered 'never'. Nothing to do."
  exit 0
fi

# ===========================================================================
# 8. Copy the folder aside, then apply
# ===========================================================================
#
# The copy is not optional and not conditional. This script may be pointed at a
# folder with no git anywhere near it, and it refuses nothing about where it
# runs, so the copy is the only thing standing between a wrong rule and
# unrecoverable work. It costs one cp.

rm -rf "$BACKUP"
mkdir -p "$BACKUP" || die "could not create $BACKUP"
cp -a "$FOLDER/." "$BACKUP/" || die "could not copy the folder aside — refusing to edit anything"
say "backup:   $BACKUP"

# Content first. Replacements are applied RIGHT TO LEFT along each line, so an
# earlier column's new length cannot move a later column.
applied=0
while IFS= read -r f; do
  awk -F'\t' -v target="$f" '$1 == target && $2 != "0"' "$APPROVED" > "$WORK/one.tsv"
  [ -s "$WORK/one.tsv" ] || continue
  awk -v hits="$WORK/one.tsv" '
    BEGIN {
      FS = "\t"
      while ((getline l < hits) > 0) {
        split(l, a, "\t"); ln = a[2] + 0; k = ++cnt[ln]
        col[ln, k] = a[3] + 0; len[ln, k] = a[4] + 0; rep[ln, k] = a[9]
      }
      close(hits)
    }
    {
      if (FNR in cnt) {
        n = cnt[FNR]
        for (i = 1; i <= n; i++) ord[i] = i
        for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++)
          if (col[FNR, ord[i]] < col[FNR, ord[j]]) { t = ord[i]; ord[i] = ord[j]; ord[j] = t }
        line = $0
        for (i = 1; i <= n; i++) {
          h = ord[i]
          line = substr(line, 1, col[FNR, h] - 1) rep[FNR, h] \
                 substr(line, col[FNR, h] + len[FNR, h])
        }
        print line
      } else print
    }
  ' "$f" > "$WORK/rewritten" && cat "$WORK/rewritten" > "$f"
  applied=$((applied + 1))
done < <(awk -F'\t' '$2 != "0" { print $1 }' "$APPROVED" | sort -u)

# File names last, longest paths first: renaming a directory entry before the
# files under it would invalidate every path already collected.
renamed=0
while IFS=$'\t' read -r f ln col len style bound place matched repl ext q; do
  d="$(dirname "$f")"; b="$(basename "$f")"
  nb="${b//"$matched"/"$repl"}"
  [ "$nb" != "$b" ] || continue
  if [ -e "$d/$nb" ]; then
    printf 'rename-across: NOT renaming %s -> %s (target exists)\n' "$b" "$nb" >&2
    continue
  fi
  mv "$f" "$d/$nb" && renamed=$((renamed + 1))
done < <(awk -F'\t' '$2 == "0"' "$APPROVED" | awk -F'\t' '{ print length($1) "\t" $0 }' | sort -rn | cut -f2-)

say "applied:  $applied file(s) edited, $renamed file(s) renamed"

# ===========================================================================
# 9. The residue pass
# ===========================================================================
#
# Scan again — same scanner, same classifier — and require that NOTHING comes
# back as replace-me or as undecided. Three things show up here, and all three
# mean the run is not done:
#
#   - a reference no rule ever covered;
#   - a hit a `replace` rule covers that is somehow still sitting there;
#   - a kind that did not exist before the run, which is what a replacement
#     that recreated another old name looks like from outside.
#
# Only the `never` pile is allowed to be non-empty.

APPROVED_BEFORE="$WORK/approved-before.tsv"
cp "$APPROVED" "$APPROVED_BEFORE"

build_filelist
scan_into "$HITS2" mask
classify "$HITS2"

missed=$(wc -l < "$APPROVED")
undecided=$(wc -l < "$OPENHITS")

if [ "$missed" -gt 0 ] || [ "$undecided" -gt 0 ]; then
  {
    printf '\nrename-across: RESIDUE PASS FAILED. The run is NOT complete.\n\n'
    if [ "$missed" -gt 0 ]; then
      printf '  %d occurrence(s) a `replace` rule covers are still there:\n' "$missed"
      awk -F'\t' -v root="$FOLDER/" '{ f = $1; sub(root, "", f);
        printf "      %s:%s  %s  (%s)\n", f, $2, $8, $11 }' "$APPROVED" | head -20
      printf '\n'
    fi
    if [ "$undecided" -gt 0 ]; then
      printf '  %d occurrence(s) no rule accounts for at all:\n' "$undecided"
      awk -F'\t' -v root="$FOLDER/" '{ f = $2; sub(root, "", f);
        printf "      %s:%s  %s\n", f, $3, $9 }' "$OPENHITS" | head -20
      printf '\n'
    fi
    printf 'The folder as it was:  %s\n' "$BACKUP"
    printf 'Restore it with:  cp -a %s/. %s/\n' "$BACKUP" "$FOLDER"
    printf 'Do not commit this tree until that list is empty or explained.\n'
  } >&2
  exit 2
fi

say ""
say "residue:  clean — every surviving occurrence is one a rule kept on purpose."
say "done.     $(wc -l < "$APPROVED_BEFORE") replacement(s) across $applied file(s); $renamed rename(s)."
say "          manifest $MANIFEST"
say "          backup   $BACKUP  (delete it once you are satisfied)"
exit 0
