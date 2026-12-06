---
description: Pick an existing plan file from plans/ and keep developing it with the user.
---

Continue developing an existing plan with the user.

---

## Step 1 — Pick a plan

List files in `plans/`.

- If there is only one file: load it automatically, tell the user which plan you're continuing.
- If there are multiple: present the list and ask the user which one to continue.

---

## Step 2 — Read the plan

Read the chosen plan file in full.

---

## Step 3 — Continue developing

Resume where the plan left off. Ask clarifying questions, fill in open sections, refine the approach. Update the plan file in place as the conversation develops.

Do NOT implement anything. Do NOT modify any code or non-plan files. The plan file is the only output of this command.

---

## Step 4 — Execute or close

- **To implement:** tell the user to run `/execute` — it will apply all changes and move the plan to `plans/done/`.
- **To mark done manually** (already implemented outside this session): move the plan file from `plans/` to `plans/done/` (create the folder if it doesn't exist).
