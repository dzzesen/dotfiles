---
name: whole-task
description: Plan, implement, and validate a complete development task without milestone pauses, then present the architectural big picture and leave changes uncommitted for review. The user explicitly triggers the single task-scoped commit afterwards. Use for whole-task rather than step-by-step review.
---

# Whole Task, One Commit

Own the task from investigation through implementation, validation, and final review. Leave the complete result uncommitted for the user to review and request further changes. "One commit" describes the eventual task-sized commit, not permission to create it. Invoking this workflow never authorizes staging or committing. Commit only after the user explicitly asks (for example, `/commit`); the user decides when review is complete. Never push, amend, merge, rebase, or switch branches without separate explicit permission.

## Understand and Plan

- Read applicable project instructions, inspect repository status, and search persistent memory when available. Verify recalled facts against the repository.
- Investigate the actual problem before editing. Inspect relevant entry points, callers, data models, dependencies, and tests. For bugs, gather evidence for the root cause rather than guessing.
- Think through the architectural fit, responsibilities, data flow, behavior changes, scope, compatibility requirements, risks, and validation needed.
- Ask necessary product, architecture, scope, or destructive-action questions up front. Recommend a choice and explain meaningful trade-offs. Do not ask about details that can be safely established from the repository.
- Present a short plan describing the intended outcome, the major pieces involved, and how correctness will be verified. This is information, not a mandatory approval gate. Proceed unless a necessary decision is unresolved.
- Internal subtasks are allowed, but do not create milestone approval gates or require `/next-step`. After the user answers a necessary question, continue unless they request a pause.

## Implement the Complete Task

- Work through the entire agreed scope without stopping for intermediate review or commits.
- Rethink touched abstractions when doing so serves the task. Prefer the simplest correct design over preserving an unsuitable existing structure. Rewrites must remain within scope and respect protected behavior and project conventions.
- Include required call-site changes, tests, migrations, configuration, and documentation. Do not fix unrelated problems.
- Preserve pre-existing user changes. If overlapping work cannot be separated safely, ask before proceeding; never revert or stash it yourself.
- Adjust the internal plan when evidence changes. Ask only when a material change requires a decision the user has not delegated. Do not conceal uncertainty or blockers to maintain uninterrupted progress.
- Keep communication quiet: omit routine narration and incremental recaps. Report important discoveries, behavior changes, risks, or blockers when they matter.

## Validate and Hand Off for Review

- Run focused checks first, then appropriate broader validation. Follow project requirements for formatters, linters, test databases, browser verification, and environment safety.
- Review the complete task diff against the original request and current plan. Check composition across callers, permissions, error handling, data integrity, edge cases, migrations, and unintended changes.
- Fix task-caused failures and validate the corrections. Distinguish unrelated failures from regressions. Never claim a check passed unless it ran successfully.
- If a blocker prevents necessary validation or safe completion, explain it and request the missing action. Do not describe an incomplete or unverified fix as complete.
- Once the task is complete, present the report below and leave all task changes uncommitted. Do not stage changes or invoke the `commit` skill automatically. Wait for the user's review; implement requested revisions and validate them without committing.
- Only when the user explicitly requests a commit, load and follow the `commit` skill. Stage only task-related changes and create one commit for the complete reviewed task, not one per internal subtask. Do not include unrelated existing changes. If task changes are inseparable from user work, ask before staging.
- If an explicitly requested commit fails, report the failure and retain the work safely.

## Explain the Problem and the Solution for a Non-Programmer

Write for someone who wants to judge the reasoning without reading or understanding code. Explain the concepts and their consequences, not the implementation inventory. A list of changed functions, files, database objects, or caller relationships is not an explanation. The user can read the code if they want those details.

Structure the final report around these real questions, combining sections when that reads naturally:

1. **What problem were we solving, and what was affected?** Describe the failed or slow activity in ordinary application terms, who or what was affected, and how the previous approach led to the problem. Separate observed facts from suspected causes. Do not claim that a timeout stack proves what consumed the entire runtime.
2. **Why this solution?** Explain the mechanism that addresses the problem and why it was preferable to the relevant alternative. State the assumption or guarantee it relies on, and any meaningful trade-off. Do not merely say that the solution is simpler, faster, or safer: explain why. Explain apparent contradictions with old warnings or comments instead of silently removing them or repeating their claims as facts.
3. **How does the application work now, and what effect does that have?** Describe the before-and-after decision process in plain language. Explain what the application now chooses, allows, rejects, delays, or avoids doing, and why that matters. Explicitly distinguish changed business rules from unchanged behavior made more efficient. If nothing changes for users except speed or reliability, say so. If a database constraint changes which data is allowed, explain the rule and what happens when it is violated; do not confuse a lookup index with a constraint.

Use only the technical terms necessary to explain the mechanism, and define them in ordinary words. Prefer application concepts such as workspace, member, reminder, and queued work over function names. Use a small diagram only when it makes the logic easier to understand; label it with concepts rather than code symbols. File references may be brief supporting anchors when required, but never the organizing structure of the explanation.

For example, do not write only: "Added an index and kept first()." Explain: "The application still takes the earliest eligible member as the source of workspace settings. Previously, the database had no shortcut matching both the eligibility rules and that order, so finding one member could require filtering and sorting other members. The new shortcut keeps eligible members grouped by workspace and already ordered. That lets the database find the same answer without repeating that work. We kept the selection rule so this performance change does not unexpectedly change anyone's reminders." Use such an explanation only when supported by the actual evidence; an available query plan is not proof of the production plan or measured speedup.

End with a short confidence and review note: what validation establishes, what remains unverified, any necessary deployment action or important risk, and that changes remain uncommitted for review. Do not let test counts, lint output, commands, or file lists dominate the explanation. Give a commit hash only after an explicitly requested commit succeeds. Mention unrelated working-tree changes when present.

Keep the report focused, not cryptic. Omit the chronology of work, code paraphrases, exhaustive alternatives, implementation trivia, and repeated summaries. Include enough causal explanation for the user to understand why the approach should work and what it does not solve. Before sending, check: could a non-programmer explain the problem, the reason for this solution, and its practical effect after reading this? If not, rewrite it.

Save durable findings and decisions to persistent memory when available, without secrets or noisy logs. If interrupted, retain a compact checkpoint so the task can resume without imposing the step-by-step workflow.
