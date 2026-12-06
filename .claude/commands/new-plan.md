---
description: Create a timestamped plan file in plans/ as the working ground for a new idea.
---

Create a working plan file for a new idea. Idea name priority: use the user-provided idea name if given → infer from conversation context if obvious → ask if genuinely unclear.

---

## Step 0 — Create the plan file

Get the current date and time. Create `plans/YYYYMMDD_HHMM <idea name>.md` in the project root (create the `plans/` folder if it doesn't exist). This file is the working ground for the idea — all notes, design decisions, open questions, and next steps go here.

Use this starting structure:

```
# Plan — <idea name>

## Goal

<one sentence: what this idea achieves>

## Motivation

<why this is worth doing>

## Open Questions

<list questions that need to be answered before implementation>

## Approach

<high-level notes on how to implement — fill in as the conversation develops>

## Architecture Diagram Changes

<only include this section if the plan adds/removes/renames a component shown in the project's architecture.md diagram, or changes a boundary-defining signature shown on it. Paste the full updated Mermaid diagram here. Omit this section entirely if architecture.md doesn't exist or isn't affected.>

## Tests

<tests to write for new functionality — required for code projects>

## Documentation Changes

<for each doc file touched: file path and section only. If the exact wording is already in Approach, reference it there — do not repeat it here.>

## Next Steps

<concrete actions to take when ready to implement>
```

---

## Step 1 — Grill, then develop the plan with the user

Unless the user says the idea is already decided, start with a grilling session: invoke the `grill-with-docs` skill in a code project, `grill-me` otherwise (both from the `mattpocock-skills` plugin). Without the plugin, grill by hand: one question at a time, walk each branch of the design until it is decided, and read the code instead of asking when it can answer. Write each decision into the plan file as it is made.

Then present the file to the user. Iterate collaboratively — fill in open questions, refine the approach. Update the plan file in place as the conversation develops.

Do NOT implement anything. Do NOT modify any code or non-plan files. The plan file is the only output of this command, apart from the glossary and decision records `grill-with-docs` writes.

---

## Step 2 — Close

When the user is satisfied, confirm the plan file is saved and tell them where it lives (`plans/YYYYMMDD_HHMM <idea name>.md`). The file stays in `plans/` until the user is ready to act on it. When ready to implement, use `/execute` — it will apply the changes and move the plan to `plans/done/`.
