---
name: implement
description: Implement a plan from plans/, or one stage of it, through /execute - test-first at the seams, closed by a two-axis code review. Fused from Matt Pocock's implement and implement-spec with the kit's /execute.
disable-model-invocation: true
argument-hint: "<plan name> [stage N]"
---

# Implement

**Fused** from Matt Pocock's `implement` and `implement-spec` (MIT, plugin
1.3.2) with this kit's `/execute`. Matt's other skills call it by this name.

In this kit the **spec** is a plan file in `plans/`, and its **tickets** are the
numbered stages under its `## Stages`, each with a `Blocked by:` line
(`.claude/CLAUDE.md` → Agent skills). There is no issue tracker to fetch from.

## Steps

1. **Name the work.** A plan, a plan and one stage, or nothing (then the plan
   most recently discussed; list `plans/` and ask if that is unclear). State the
   plan's title, and the stage if one was named, before starting. Ask when a
   name matches more than one plan.

2. **Run it through `/execute`.** Read `.claude/commands/execute.md` and follow
   it in full, with the plan (and stage) as its argument. Its routing table
   picks the lane; its preflight, `VISION.md` check, security pause, verifier,
   mutation protocol, commit and stop rules all apply unchanged. Do not restate
   or skip any of them here.
   - **One stage, or a plan with no stages** is Matt's `implement`: `/execute`
     usually runs it inline.
   - **A whole plan with stages** is Matt's `implement-spec`: `/execute` routes it
     to the orchestrated lane. Read the stages as a **task graph**: a stage is on
     the **frontier** when every stage in its `Blocked by:` line is done. Frontier
     stages may run at the same time only under the lane's disjoint-writes rule,
     and a stage that builds on another never runs beside it.

3. **Build test-first.** Each stage is built by calling the Skill tool with
   `tdd`, at the seams the plan names: one red-green slice at a time. Run the
   typechecker and single test files often, and the full suite once at the end
   of each stage. Where the project has no test suite, say so, as `/execute`
   requires, and name what stands in.

4. **Review every stage with `code-review`.** Under `/implement` the review step
   is never optional: where `/execute` calls its reviewer (I5 inline, O5
   orchestrated), call the Skill tool with `code-review`, with the commit before
   the stage as the fixed point and this plan as the spec. Fix what it finds,
   proving each fix red then green, in one fresh worker. Where `/execute`'s
   security override applies, the review and its fixes come BEFORE the stage's
   commit; otherwise they go in as a commit on top.

5. **Finish as `/execute` does**: `update-doc`, the plan to `plans/done/` when its
   last stage lands, `/roadmap` sync where the plan is a queue row, one-line
   commits, push. Report which lane each stage took and every `code-review`
   finding left open.
