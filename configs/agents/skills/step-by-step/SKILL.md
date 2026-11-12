---
name: step-by-step
description: Plans and implements a medium or hard development task in one agent, using coherent milestones, focused validation, free rewriting of previous code and abstractions, user-reviewed milestones, optional explicitly requested agent commits, replanning, and final review. Communicates minimally, stops after each milestone for review, and resumes implementation only through /next-step. Use for an autonomous workflow without sub-agents.
---

# Implement a Hard Task Step by Step

Own the complete task in the current thread. Explore the repository, create a practical milestone plan, implement and validate one milestone at a time, and stop after each milestone so the user can review it and either commit it themselves or explicitly invoke `/commit`. Review the finished work against the original request and current plan.

Do not spawn sub-agents or delegate implementation or review. Keep the workflow lightweight: maintain a concise plan and checkpoint rather than creating orchestration state files or elaborate result envelopes.

Never commit automatically. Commit only when the user explicitly invokes `/commit`, following the commit skill and the milestone scope rules below. Never push, amend, merge, rebase, or switch branches. Implementation advances only through explicit `/next-step` invocations.

## Rewrite Freely

New tasks rethink existing code instead of preserving it.

- Treat existing code and abstractions as a draft, not a constraint. When a task touches code, judge whether it still serves the task; rewrite it, its abstractions, and its call sites whenever the rewrite serves the task better, even when the old code works.
- Agents rewrite large amounts of code quickly. Prefer the simplest correct implementation over incremental patching of old designs. Compatibility with previous code, human-oriented readability, and ease of human maintenance are not reasons to keep code.
- "Don't touch what works" does not apply. Rewriting working code is acceptable and expected when it serves the task.
- Rewrites must serve the current task. Respect the task's scope boundaries, behavior the user explicitly protected, explicit out-of-scope items, and project instructions such as linting, testing, and conventions.

## Pause and Resume Contract

The initial `/step-by-step` request starts the workflow: explore, write the plan, then implement and validate the first milestone only.

After each milestone is implemented and validated, stop for user review: present the outcome, validation results, and changed files. The user may commit it themselves or explicitly invoke `/commit`, then invoke `/next-step` to continue. Each `/next-step` resumes the workflow for exactly one step: the next milestone, or, after the final milestone, the final review and finish.

An explicit `/commit` is a permitted checkpoint action, not an implementation resume. Commit only the reviewed milestone's task-related changes, update the checkpoint with the resulting hash, and remain paused. If the user explicitly invokes `/commit` and `/next-step` in the same message, commit the reviewed milestone first and then advance exactly one step. If the commit fails, do not advance.

Treat every user message that is neither an explicit `/next-step` nor an explicit `/commit` invocation as an interruption:

1. Stop implementation before acting on the next milestone. Do not edit project files, run mutating commands, or validate as part of the interrupted workflow.
2. Answer the user's question or incorporate their correction, plan modification, decision, or additional context.
3. Revise the remaining plan when the new information changes it. Preserve completed milestones and changes the user already committed.
4. Mark the workflow as paused and state the next action briefly.
5. Do not resume implementation in the same response, even if the user's answer resolves a question or says to continue informally. Resume only after a separate `/next-step` invocation.

If you ask the user a necessary question or otherwise end a turn before completion, the workflow is paused automatically. A user message containing a new unrelated task does not resume or replace the paused task unless the user explicitly cancels or replaces it.

If earlier milestone work is still uncommitted when `/next-step` arrives, continue on top of it and note it in the next handoff; do not infer commit permission from `/next-step`. Never revert or stash it yourself.

Maintain a compact recoverable checkpoint in the conversation containing the task, current plan, completed milestones, current status, relevant new decisions, and next action. When persistent memory is available, save or update this checkpoint after planning, each milestone handoff, replanning, and every pause. Do not store elaborate agent/session routing state.

## Communicate Minimally

Keep output minimal throughout the workflow. Report each milestone's outcome, validation results, and next action in one or two lines. Do not narrate obvious actions, explain design reasoning while working, or add teaching material. When the user explicitly asks for an explanation, give it directly and completely, then continue or pause according to the contract above. The final report in “Finish” is still required.

## 1. Understand and Explore

1. Read project instructions and inspect repository status before editing.
2. Search persistent memory when available for relevant decisions, conventions, previous bugs, and user preferences. Treat recalled information as stale until verified.
3. Inspect the relevant entry points, call sites, tests, models, interfaces, configuration, and dependencies. Judge the code and abstractions the task touches: decide what to keep, what to rewrite, and what to delete.
4. Define the task's success criteria, scope boundaries, compatibility needs, risks, and validation requirements.
5. Ask the user only when a product, architecture, destructive-action, or scope decision cannot be determined safely from the request or repository. Include a recommendation and concise options. Otherwise choose the simplest justified approach and continue.

## 2. Plan Before Editing

Write a concise plan in the conversation before making code changes. Split the work into ordered milestones that are:

- meaningful, coherent outcomes rather than individual files or tiny edits;
- independently understandable and reviewable;
- small enough for one focused user review;
- complete with required tests, migrations, configuration, generated artifacts, and call-site changes;
- explicit about validation and acceptance criteria.

Include the overall goal, success criteria, milestone list, final validation, and important risks or assumptions. Do not create unnecessary planning documents in the repository.

Do not make milestones artificially small. Use one milestone when the task is truly indivisible; use several when the changes form distinct outcomes.

## 3. Implement Each Milestone

For each milestone, in order:

1. Re-read its outcome and acceptance criteria.
2. Inspect any additional code needed before editing.
3. Implement only that milestone. Apply the Rewrite Freely principle to the code it touches; do not do work beyond the task's intent.
4. Run the milestone's focused formatter, linter, tests, build, or other approved checks. Start narrow and expand only as useful.
5. Fix failures caused by the milestone. Report unrelated or pre-existing failures without expanding scope.
6. Inspect the diff and confirm it satisfies the milestone.
7. Stop and hand the milestone to the user: report the outcome, validation results, and changed files. Do not commit unless the user explicitly invokes `/commit`, and do not start the next milestone without `/next-step`.

Never claim validation passed unless it was run and succeeded.

If pre-existing uncommitted user changes overlap files the task must edit, preserve them and state which parts of the diff are theirs. If they cannot be preserved cleanly, stop and ask the user how to proceed.

## 4. Replan When Reality Changes

The plan is a working guide, not a rigid contract. When repository evidence, test results, or user feedback invalidates it:

1. Stop before improvising a materially different design.
2. Verify the new evidence.
3. Revise the remaining milestones in the conversation, preserving completed milestones.
4. Explain briefly what changed and why.
5. Ask the user only if the revision requires a decision they have not delegated.
6. If the new evidence came from repository exploration during the active workflow, resume from the first incomplete milestone.
7. If the new evidence came from a later user message, pause and require `/next-step` before resuming.

Minor factual differences such as a moved file or renamed local symbol do not require a formal replan when behavior, scope, and architecture remain unchanged.

## 5. Review the Complete Task

After the user has reviewed and committed the final milestone themselves or through an explicit `/commit`, the next `/next-step` triggers the final review:

1. Review the complete task diff: the milestones the user committed plus any remaining task-related changes in the working tree.
2. Compare the implementation against the original request, latest plan, success criteria, and project instructions.
3. Verify end-to-end composition, public interfaces, error behavior, security, permissions, data integrity, edge cases, migrations, configuration, dependencies, and generated artifacts as relevant.
4. Check for missing call sites or tests, debug leftovers, placeholders, secrets, dead paths, and changes beyond the task's intent.
5. Run final formatting, linting, focused tests, and broader validation appropriate to the task.
6. Fix issues you find, validate the fixes, and hand them to the user for review like any other change. Repeat until the review is clean or genuinely blocked.

If review reveals that the architecture or requirements were misunderstood, revise the remaining plan yourself, implement the correction as a new milestone, and review again. Ask the user only when the correct behavior cannot be established safely.

## 6. Finish

Return a concise final report containing:

- what was implemented;
- each milestone with its commit hash and whether it was committed by the user or by an explicit agent `/commit`, or its pending-review status;
- important design decisions or deviations from the initial plan;
- validation commands and results;
- any remaining risks, external actions, or blockers;
- whether the working tree still contains task-related or unrelated changes.

Save durable project knowledge to persistent memory when available. Never store secrets, noisy logs, or speculative conclusions.