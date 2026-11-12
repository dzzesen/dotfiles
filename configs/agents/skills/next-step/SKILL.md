---
name: next-step
description: Resumes a paused step-by-step development workflow from its latest plan and checkpoint. Use only when the user explicitly invokes /next-step after asking a question, changing the plan, supplying context, answering a blocker, or otherwise interrupting the workflow.
disable-model-invocation: true
---

# Resume a Step-by-Step Task

Treat `/next-step` as the user's explicit instruction to resume the currently paused `step-by-step` workflow. Do not use this skill automatically or interpret words such as “continue,” “looks good,” or “go ahead” as equivalent.

## Resume

1. Read `../step-by-step/SKILL.md` and follow its planning, implementation, commit, review, safety, validation, communication, and pause/resume rules.
2. Recover the active task, latest plan, completed milestones and commits, user decisions, pause reason, and next action from the current conversation and persistent-memory checkpoint when available.
3. Inspect current repository status and recent local task commits before editing. Treat persisted state as potentially stale and reconcile it with the repository. Never fetch, pull, push, or contact remote servers.
4. Incorporate all context and plan changes the user supplied while the workflow was paused. Do not silently restore an older plan.
5. Confirm that every unresolved question required for the next action has been answered. If not, ask only for the missing decision and pause again.
6. Resume at the first incomplete or newly revised milestone. If implementation milestones are complete, resume final review. If review exposed corrections, resume the corresponding correction milestone and then repeat final review.
7. Implement and validate exactly one workflow step, then stop for review. Continue farther only when the current invocation is the final review and no correction milestone is needed.
8. Maintain the compact checkpoint required by `step-by-step` after each milestone commit, replan, pause, and completion.

`/next-step` does not authorize a commit. Commit only when the user explicitly invokes `/commit`. When `/commit` and `/next-step` are explicitly invoked in the same message, commit the reviewed milestone first, then advance exactly one step; do not advance if the commit fails. Neither command authorizes pushing, amending, merging, rebasing, switching branches, or including unrelated user changes.

## Missing or Completed Workflow

- If no paused `step-by-step` task can be recovered, ask the user to start one with `/step-by-step <task>` or identify the task to resume. Do not invent or initialize a task.
- If the active task is already complete, report its completion, commits, validation state, and working-tree status. Do not redo the work.
- If repository changes made during the pause conflict with the saved plan, preserve them, explain the conflict, and pause for a decision only when the safe path cannot be determined from the task and repository.
