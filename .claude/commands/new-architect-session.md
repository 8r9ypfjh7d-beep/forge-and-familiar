---
description: Write a copyable prompt that opens a CONVERSATION with the architect of record in a fresh session - the tier, the open inbox, the grant, the branch to pull
---

Write the prompt the owner will paste into a **fresh session** to talk with the
architect of record about what the theoretical tier's inbox is holding.

**This is not `/architect`.** That one RUNS the architect as a subagent, on a
brief, to a report. This one hands the owner a prompt so they can *converse*
with it directly — argue, be argued with, and decide together before anything is
written. Use it when the owner says they want to talk to the architect, when a
decision is still forming, or when a previous run came back hedged and the
reason was the brief rather than the question.

**It is also not `/next-prompt`.** That hands WORK to a machine with different
capabilities. This hands a QUESTION to a role, on the same repo.

Output ONE fenced code block the owner can copy whole. Prose around it is for
the owner, never inside it.

**Then offer to open the session for them** — see *Spawning it* at the bottom.
The prompt is the deliverable either way; the spawn is a convenience, and the
owner may not want it.

---

## Step 0 — Is there anything to talk about?

1. `ls <project>/spec/`. **No `spec/` folder means no tier**, so there is no
   architect and nothing here applies. Say so and stop.
2. Read the project's LIVE inbox (the file its `CLAUDE.md` names). Collect every
   entry that is `OPEN` **or has no status line at all** — an entry nobody gave
   a status is not a settled one.
3. **Nothing open?** Say so and ask what the owner wants to discuss. A
   conversation about a question not yet written down is legitimate; offer to
   file it first, because a prompt pointing at nothing wastes the session.

---

## What the prompt must contain

Each of these exists because leaving it out cost a session.

1. **Who it is and what it owns** — the architect of record, the tier, and the
   line that defines the tier: *when a document and the code disagree, which one
   is wrong?*

2. **THE GRANT, and that it does not have one yet — with the reason, or the
   owner reads it as a leash.** The hook refuses writes to the protected folder
   until a `.spec-unlock` exists carrying the owner's words. Tell it to ASK when
   it actually needs one, rather than meeting the refusal mid-thought and
   reading it as a bug.

   **Say WHY there is none, because it is not a restriction anybody chose to
   impose.** The grant is per conversation, in the owner's words — and the owner
   is about to be *in* that conversation, so that is where it is given. It is
   also the only place it CAN be given: `.spec-unlock` is gitignored
   (`**/.spec-unlock`) and has never been committed, so a grant file written in
   the orchestrator's checkout cannot reach a spawned session's clone. The
   architect writes it there, from words the owner types there. Pre-seeding one
   with words from an older conversation is exactly the stale grant the
   mechanism exists to refuse.

3. **That this is a CONVERSATION, not a run.** Say "do not write anything yet"
   in as many words. Without it, an architect prompt reads as a task and it
   starts amending — which is the opposite of what the owner asked for.

4. **A read order, not a summary.** Name the files and the sections, shortest
   path first: the spec index, the open entry, the tier files it touches, the
   retired entries carrying the argument. **Point, do not restate** — the entry
   IS the referral brief, and a paraphrase competes with it.

5. **WHICH BRANCH, and how to get it.** Name the branch and give the literal
   command (`git fetch origin <branch> && git checkout <branch>`), plus whether
   everything is pushed and the HEAD commit. A fresh session on another machine
   has none of it. *This is the one that gets forgotten.*

6. **What the owner wants out of it**, as questions rather than instructions —
   including, explicitly, permission to say the owner is wrong. An architect
   that believes the decision is settled will transcribe rather than think.

7. **Do not trust the orchestrator's summaries; read the files.** Say it
   outright. A run on 2026-09-09 reported that being told three objections had
   "failed" nearly cost two rules that turned out to be necessary — the
   compression, not the reasoning, was the defect.

8. **What is only in the current conversation and therefore lost.** Be honest
   about the gap: subagent reports usually live nowhere on disk, and only their
   conclusions were committed. If something matters and is not in a file, either
   put it in the prompt or file it first and say which.

9. **The project's standing state that changes the answer** — for Kelvox, that
   nothing is shipped, so a format change is a clean break with no migration.
   Whatever the equivalent is elsewhere.

10. **Known noise.** A failing gate or a flaky test the reader will meet and
    misdiagnose, named with its cause in one sentence, and whether it is
    related.

---

## What to leave OUT

- **The answer.** If the prompt argues the case, the architect is reviewing the
  orchestrator's position rather than reading the tier.
- **Re-stated file contents.** Anything on disk is a path, not a paste.
- **Constraints the owner did not set.** Every boundary the prompt draws is one
  the architect will not cross; draw only the owner's.

---

## After writing it

Say in one line what is committed and pushed, so the owner knows the fresh
session will actually see it. If anything is uncommitted, commit and push it
first — a prompt naming a branch that lacks the work is the failure this whole
command exists to prevent.

---

## Spawning it

**Always offer; never spawn unasked.** A session costs money and the owner may
prefer to paste it into a terminal they are already sitting in.

When they say yes, use the remote-session tool (`create_session` on the
claude-code-remote MCP server) with:

- **`model` — PASS IT EXPLICITLY. This is the one that gets forgotten, and it
  was forgotten the first time this command ran.** `create_session` **inherits
  the calling session's model** when `model` is omitted, so an orchestrator
  running on Opus silently spawns an Opus architect. Read the project's
  `CLAUDE.md` for the `## The architect` block — a two-row table naming the
  architect of record's model and the junior's, or `NONE` where a project has no
  junior. That block is the answer; do not carry another project's holder over,
  because the choice is made per project for that project's reasons. Model ids
  come from the environment preamble, never from memory. If the project has no
  block yet, fall back to the holder named in its prose and say in your reply
  which model you used and that the project needs the block.
- `prompt` — the fenced block, verbatim. It already carries the branch and the
  checkout commands, so the spawned session lands in the right place itself.
- `title` — name it for the question, not the role: *"Architect — the
  pending-unfriend list"*, not *"Architect session"*. The owner will be picking
  it out of a list later.
- `source_url` / `source_revision` — the repo and the branch, when the session
  should start from a clean checkout rather than inheriting this one's.
- `permission_mode` — **never `plan`**. A plan-mode session BLOCKS on an
  approval prompt in the web UI, which for a conversation the owner has not
  opened yet means it stalls indefinitely.
- `tags` — the project and the role, so the owner can find it again.

**Spawned the wrong model?** Archive it (`archive_session`) and spawn again
rather than letting two run. Say plainly that the earlier one was wrong, and
tell the NEW session that a previous run of its role was on the wrong model, so
it weighs those conclusions as a colleague's work to be checked rather than as
settled.

**Say plainly where the conversation happens.** A spawned session cannot message
back into the current one. The owner talks to it in ITS transcript, on the web
or wherever they opened it — so hand them the session id and say that is where
to look. If they want a back-and-forth in the session they are already in,
pasting the prompt is the better path and it is worth saying so.

**Do not spawn one per question.** If a session for this tier is already open
and unanswered, say so and offer to send the new question to that one instead —
the architect's value comes from seeing entries together, and a second session
starts from nothing.
