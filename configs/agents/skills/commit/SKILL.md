---
name: commit
description: Commits changes in the current git repository. Reviews the diff, writes a concise commit message with a lowercase first letter, flags notable or risky changes before committing, and never pushes without explicit confirmation. Use when the user asks to "commit", "commit changes", or similar.
---

# Commit changes

When the user asks to commit changes in the current repository:

1. Run `git status --short --branch` and `git diff --stat` (and `git --no-pager diff` for
   unstaged, `git --no-pager diff --cached` for staged) to understand what changed.
2. Read the actual diff for anything non-trivial — don't commit blind.
3. Before committing, briefly flag anything that materially changes behavior or removes
   standing instructions/config (e.g. deleted AGENTS.md sections, changed CI, removed tests).
   One or two sentences. Don't ask for permission for ordinary changes.
4. Decide what to commit:
   - If a `step-by-step` workflow is active, commit only the reviewed milestone's task-related files recorded in its latest checkpoint. Preserve unrelated changes. If staged changes include unrelated work, stop and ask the user how to proceed.
   - Otherwise, if there are already staged changes, commit ONLY what's staged. Do not stage anything else; do not unstage what's there.
   - Otherwise, stage everything (modified and untracked) and commit it all.
5. Write a concise commit message:
   - Imperative mood, lowercase first letter of the subject line
     (e.g. "replace AGENTS.md with persistent-memory instructions").
   - No trailing period, ≤72 chars on the subject line.
   - One short body paragraph only if context is non-obvious.
   - Match the project's existing commit style if it has a clear convention.
6. Commit with `git commit -m "<message>"`.
7. Do NOT push. Report the commit hash, branch, and that it's not pushed. If a step-by-step workflow is active, update its checkpoint with the commit hash and remain paused unless the same user message also explicitly invoked `/next-step`. Otherwise, ask whether to push.
8. If the working tree is clean (nothing staged and nothing unstaged), say so — don't make
   an empty commit.

Never:
- Push without explicit confirmation.
- Add Co-authored-by / Generated-by / AI trailer lines.
- Use `--no-verify` or amend a previous commit unless explicitly asked.
- Treat `/next-step` alone as permission to commit.