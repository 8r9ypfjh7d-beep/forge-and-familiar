---
name: rename-across
description: Rename a list of names throughout a folder by answering a script's questions per KIND of occurrence - the round loop, the rule vocabulary, which model answers what, and what to do when the residue pass fails
---

# Renaming a list of names throughout a folder

**Invoked as `/rename-across`, or loaded by an agent that needs a rename done
properly** — a vocabulary change, a module renamed, a concept renamed across code
and docs at once. The driver is `commands/rename-across.sh`, run from
`projects/claude code/` the same way `mutate.sh` and `commit-sweep-scan.sh` are.

**It was internal until 2026-09-13, and the underscore was removed for two
reasons.** Claude Code lists every skill in the slash menu whatever it is
called, so `_`-prefixing it made the menu entry misleading rather than hidden —
it was typeable and labelled as though it were not. And a rename starts with the
owner noticing a name is wrong, so a skill only an agent could reach had no
trigger: nothing made anyone load it.

**When the owner types it**, expect only a folder and the names — work out the
pairs file and the scratch dir yourself, show the questions in the terminal, and
ask the owner only about the kinds you genuinely cannot judge (see *How to
decide*). Do not hand them the script's raw output and ask them to answer twelve
questions; that is the job being delegated to you.

**Do not do a rename by hand instead of this.** A rename is never one `sed`: the
same name lives in code, in docs, in comments, in file names and in headings, in
every capitalisation, and sometimes inside a longer word that must NOT change.
By hand you miss references. With a blind find-and-replace you corrupt the ones
you should have left alone. Neither failure is visible until later, and the
second is worse than not doing the rename at all.

---

## The division of labour

**The script finds and applies. You judge. Neither does the other's job.**

The script groups every occurrence into **kinds** by facts it can measure — which
name, which capitalisation, whether the hit is a whole word or buried in a longer
one, whether it sits in a heading, a comment, prose, code, or a file name — and
then stops and asks. It never decides whether a hit *means* the thing being
renamed. It never calls a model.

You answer **per kind, not per hit**. That is what makes this affordable: one
answer retires every remaining hit of that shape, so four hundred hits typically
cost a handful of questions.

---

## The round loop

```bash
cd "projects/claude code"
W=/tmp/rename-$$          # any scratch dir; it must PERSIST across rounds
cat > "$W/pairs.txt" <<'EOF'
FastHashStr -> FastHashMap
gluffa -> inout
EOF

commands/rename-across.sh --folder <dir> --pairs "$W/pairs.txt" --work "$W"
```

1. It writes `$W/questions.txt` and exits **10**. Exit 10 is "your turn", not an
   error.
2. Read the questions. Append a rule per `[Qn]` to `$W/rules.txt`.
3. Run the same command again. It applies what the rules now cover and asks
   about whatever is left.
4. When nothing is left to ask it applies, runs the residue pass, and exits 0.

**The work dir must be the same every round.** Question numbers live in
`$W/kinds.txt` and only stay stable because that file persists; a fresh work dir
renumbers everything and your rules then answer the wrong questions.

**Never edit files in the target folder yourself during a run.** The script
re-scans every round, and a hand edit turns into a kind nobody asked about —
which the residue pass then reports as a missed reference.

---

## What a question looks like, and what an answer looks like

```
[Q2] pair: FastHashStr -> FastHashMap
     kind: substring, in code, in .h files (aswritten spelling)
     hits: 6
     e.g. src/hash.h:31
     e.g. src/hash.h:44
```

```
[Q1] action: replace
[Q2] action: never
     # FastHashStrBucket is a different type; renaming it would be wrong
[Q5] action: replace
     glob: containers.md
```

Legal fields, and nothing else:

| field | meaning |
|---|---|
| `action:` | **required.** `replace` or `never`. |
| `scope:` | optional **confirmation**: `identifier`, `whole-word`, `substring`, `heading`, `comment`, `filename`, `any`. It must AGREE with the kind the question states, or the script refuses the rule. It is there to catch you answering a different question than the one asked — not to redirect one. |
| `cases:` | optional confirmation of the capitalisation, same rule. |
| `glob:` | optional narrowing to matching file names. |
| `regex:` + `replacement:` + `confirm-hits:` | the escape hatch. See below. |

**A `glob:` narrows; it does not decide the rest.** The hits it leaves behind
come back as their own question with their own number. So answering "replace,
but only in `containers.md`" is safe: you have not quietly said *leave* about
`old/notes.md`. Use it exactly when one kind holds two right answers, which is
common — the same word is a live reference in `docs/` and history in `old/`.

**Comments are free.** A `#` line inside a block is ignored by the script and is
the only place the *reason* for a `never` survives. Write it.

---

## How to decide

- **`never` for a hit that merely shares the spelling.** `FastHashStrBucket`
  when renaming `FastHashStr`. A different type, a different project, an English
  word that happens to match.
- **`never` for history.** Changelogs, `old/` folders, dated notes, a plan in
  `plans/done/`, a commit message quoted in a doc. Rewriting the past makes the
  record wrong, and a record nobody can trust is worse than an out-of-date name.
- **`never` for an external name you do not own** — a dependency, an API field,
  a file format, a URL. Renaming those is not a rename, it is a break.
- **`replace` otherwise**, including in comments, headings and file names. Those
  are the hits a hand-run rename misses, and the ones the reader notices first.
- **When you genuinely cannot tell, stop and ask the user.** Say which kind and
  show the examples. That costs one question; a wrong `replace` costs a silent
  corruption, and a wrong `never` leaves a half-done rename that reads as
  finished.

### The regex escape hatch

Only when the vocabulary above genuinely cannot express the rule. You must state
`confirm-hits:` with the real number of matches, and the script refuses the rule
when your number is wrong. **Do not adjust the number to fit** — being wrong
about the count is how you find out you were wrong about the pattern, before
anything is written. A subtly wrong regex silently widens the blast radius of
the one operation that exists to stay narrow.

---

## Which model answers

| role | model | why |
|---|---|---|
| the **pattern** answers — every `[Qn]` rule | **opus** | a rule retires a whole shape of occurrence at once, so a wrong one ships corruption nobody re-reads. This is the expensive judgement and it is not delegable downward. |
| leftover per-hit confirmations, and running the rounds | **sonnet** | individually visible and individually recoverable. |

**Never Haiku, for either.** The project rule in
`skills/_execute-orchestration/SKILL.md` applies with full force here: the
capability that degrades first is refusing to wave something through, and
waving a kind through is exactly what this loop asks for.

The agent that wants the rename prepares the pairs file and hands the loop to a
cheaper model; it does not sit in the loop for every hit. It does answer the
pattern questions, or hands those to opus.

---

## The three safety layers, and what to do when one fires

The script copies the whole folder aside before writing anything, writes a
manifest first (every change and the rule that decided it), and after applying
scans again and re-runs the same classifier.

**Exit 2 means the residue pass failed: old names survive that no `never` rule
accounts for.** The run is not complete, whatever the earlier output said.

1. **Do not commit.** A rename that is 99% correct is the expensive kind of
   wrong, and it reads as finished.
2. Read the list the script printed. Each entry is either a kind you never
   answered, a kind you said `replace` about that did not get replaced (a
   read-only file, a failed write), or a kind that did not exist before — which
   is what a replacement that recreated another old name looks like.
3. Restore from the backup the script names: `cp -a <backup>/. <folder>/`.
4. Fix the cause — usually one more rule, sometimes a pairs file that needs
   splitting — and run the loop again from the restored tree.

**Report the manifest path and the counts when you are done**, not "the rename is
complete". The manifest is the only thing that says what actually changed.

---

## What it will not do, and do not add it

**The script is handed a folder and refuses nothing about where it runs.** No git
check, no project-boundary check, no "is this one project" guard. That is the
owner's decision (2026-09-11): a guard there would be the mechanical half making
a judgement call, and pointing it at the right folder is the caller's job. If a
run goes wrong in the wrong folder, the backup is the answer — not a new
refusal.

It does refuse malformed input, which is a different thing: an unknown rule
field, a `scope` contradicting its question, a regex whose count is wrong, a
question answered twice, and a pairs file that renames A to B while also
renaming B (the result would depend on which ran first — split it into two runs).

**It also refuses two approved replacements that cover the same text**, which is
what a pair list like `Map -> Dict` plus `MapKey -> DictKey` produces: `MapKey`
is a whole-word hit of one pair and a substring hit of the other. Splicing one
replacement into the middle of the other gives nonsense, not a rename. Nothing is
written — answer one of the two kinds `never`, or split the pairs into two runs.

---

## Code files

- `commands/rename-across.sh` — the script. `--help` prints the full contract.
- `commands/rename-across-test.sh` — its test suite. Takes an optional substring
  filter, so one named assertion can be selected for a mutation pass.

## Optimizations and Features

- **Kinds, not hits.** The questions are grouped by measurable shape so the
  model is consulted once per kind. This is the whole economy of the tool; a
  change that asks per hit makes it unusable.
- **One pair covers every capitalisation.** A name is split into words and
  re-rendered as pascal, camel, snake, kebab, MACRO and title, and the new name
  is written back in the SAME style as the old one matched. `HTTPServer` splits
  as `http server`, not `h t t p server`.
- **The glob remainder is a new question, never a silent "leave it".** Decided
  by omission is the one outcome this tool must never produce.
- **The residue pass masks the new names before searching.** Without it a rename
  whose new name contains its old one — `Map` -> `HashMap` — would report a
  perfect run as a total failure, because every successful replacement leaves the
  old name inside the new one.
- **Kind keys never travel through `awk -v`.** awk processes escape sequences in
  a `-v` assignment, so a key carrying a glob arrived with its backslashes eaten
  and matched nothing — which printed a question with no number and a hit count
  of zero. They go through the environment instead.
- **The pairs file is excluded from the scan.** It is a list of the old names by
  construction, so scanning it invents a kind per pair and, when it sits inside
  the folder being renamed, rewrites the caller's own input underneath them.
- **The file list is passed NUL-delimited.** This repo is full of paths with
  spaces in them, and a word-split list scans the wrong files or none.
- **File names are renamed longest-path-first**, so renaming a directory entry
  cannot invalidate the paths collected under it.
- **Replacements are applied right-to-left along each line**, so an earlier
  column's new length cannot move a later one.
- **Overlapping approved hits are refused before any write.** Right-to-left
  splicing makes a line's own replacements safe, but two PAIRS can cover the same
  text, and there the splice writes one replacement inside the other. The residue
  pass would notice afterwards; refusing up front leaves the folder untouched.
