---
name: qa-report
description: Writes a short non-technical QA report for a QA specialist coworker after completing a development task. Use when the user asks for a "QA report", "report for QA", or similar after finishing a task.
---

# QA Report

Write a short change report for a QA specialist after a completed task. Describe only what changed from the user's perspective. The specialist already knows how to test; do not provide testing instructions or advice.

## How to Gather the Changes

1. Recover the completed task from the current conversation: the original request, what was implemented, corrections made during review, and user decisions.
2. Inspect the task's commits and working-tree changes only if the conversation lacks details. Ignore changes unrelated to the task.
3. Distinguish user-visible changes from internal ones. Omit refactors, tests, logging, migrations, and other implementation details. Describe their visible effects only when those effects changed.
4. Verify the exact UI labels, locations, and behavior from the conversation or task-related code. Do not invent labels or hide missing context behind vague descriptions.

## Content Rules

Write about what the user can see and do, never about how the code works.

- Describe only changes: what is new, what looks different, what now works, or what was removed.
- Write every bullet in complete sentences with an explicit subject and verb. Do not use fragments or compressed lists of unrelated elements.
- Name the specific UI element, its location, and its changed behavior or destination. Use the pattern: "The [element label and type] in [section/page/tab] now [visible behavior]." Name the actor when permissions or identity matter.
- Avoid vague statements such as "Birthday, anniversary, settings, wishlist, and gift links open the correct web page as the person clicking." Describe each distinct control and destination explicitly. For example, when supported by the task evidence: "The View all birthdays button in the Birthdays section of the Home tab now opens the birthdays page on the website."
- Use only UI vocabulary. Never use code identifiers, file paths, function or class names, database or API terms, or model names. Visible setting labels are allowed.
- If an element has no label, describe its appearance and location precisely, such as "the disclaimer under the bot's answers."
- Prefer plain verbs: added, changed, removed, fixed, now.
- Do not include prerequisites, setup steps, verification hints, testing advice, or instructions such as "check," "try," "click," or "make sure."
- Describe relevant role, plan, or failure conditions as product behavior, not as instructions to the tester.
- Mention temporary states or limitations only when they are part of the changed visible behavior. Do not include test coverage, developer-simulation advice, or unchanged behavior.

## Length Rules — the Main Requirement

The report must be short. Its length must match the amount of changes:

- 1–3 changes: one sentence or up to 3 one-line bullets. No headers.
- 4–9 changes: one-line bullets, optionally grouped under 2–3 short headers.
- Many changes: group by the UI area the tester knows; still one line per change; hard cap around 20 lines. If you exceed it, drop internal changes and merge similar ones until you fit.

Never pad: no introductions, no summaries of the obvious, no "let me know if you have questions", no AI-generated filler. Every line must carry information the tester needs.

## Format

- Output the report directly in the chat, inside a single plain markdown block so it is easy to copy and paste.
- Language: simple, neutral, jargon-free English matching the product's UI vocabulary.
- The report must be immediately understandable without seeing the code or the conversation.

## Example

For a task that added like/dislike/remove buttons under the bot's answers:

```markdown
What's new in the bot's answers (Messages tab):
- New bot answers in the Messages tab now include thumbs-up, thumbs-down, and delete buttons below the answer.
- The thumbs-down button below a bot answer in the Messages tab opens a comment window that requires a comment before submission.
- The delete button below a bot answer in the Messages tab removes that answer from the chat.
```