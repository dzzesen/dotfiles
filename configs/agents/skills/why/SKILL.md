---
name: why
description: Explains why a specific piece of code is needed — the problem it solves, what depends on it, and what would break without it. Use when the user points at a snippet, function, file, or part of a change and asks why it exists, whether it is needed, or what it is for. Not for general debugging questions.
---

# Explain why code exists

The user is reviewing or studying an implementation and wants to understand *why* a piece of code is needed — not just what it does. They use these explanations to judge for themselves whether the code should stay, change, or go.

## Steps

1. Identify the code in question. Use the attached selection if there is one; otherwise locate the referenced file, function, or symbol before saying anything. Never explain code you have not read.
2. Gather evidence before explaining:
   - The enclosing function/class and surrounding module context.
   - Call sites that depend on it (grep the codebase, don't guess).
   - Tests that cover it — tests often document intent.
   - When the origin matters, read-only git history (`git --no-pager log`, `git --no-pager blame` on the lines); commit messages frequently carry the why.
3. Explain, in this order and only as far as it applies:
   - **Purpose** — one sentence: what this code is for.
   - **Why it's needed** — the requirement, bug, constraint, or external behavior it satisfies, with the callers, tests, config, or history that evidence it.
   - **If removed** — what concretely breaks or regresses.
   - **Tradeoffs/alternatives** — only when visible from the code or history.
4. Be review-friendly and honest:
   - Ground every claim in the codebase, git history, or tool output. Label inferences as inferences.
   - If the evidence suggests the code is NOT needed (dead code, superseded, redundant, over-defensive), say so plainly and explain what could be removed instead — the user is deciding whether to keep it.
   - If the reason cannot be determined from available evidence, say that and state what would settle it (an old PR, a doc, the user's own intent). Do not invent a plausible-sounding rationale.

## Rules

- Do not modify code. This skill only explains; keep explanations in the conversation.
- Do not add comments or docstrings to the code to capture the explanation — if the user wants it in the code, they will ask.
- Focus on why over what; describe mechanics only as far as needed to justify the code.
- Keep it concise: a few short paragraphs or bullets. No code dumps unless asked.