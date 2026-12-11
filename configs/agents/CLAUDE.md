@~/dev/dotfiles/configs/agents/AGENTS.md

# Claude Code Instructions

## Sandbox

- When a command fails in the sandbox, check `sandbox.excludedCommands` and
  `permissions.allow` in `~/.claude/settings.json` and the project's
  `.claude/settings*.json` before bypassing the sandbox.
- If a rule covers the command, run it again as a standalone command, not in a
  chain with `&&`, `;`, `|` or a leading `cd`, so the rule matches. Bypass the
  sandbox only when no rule covers the command.
- Inside the sandbox, `git status` and `ls` may show untracked entries such as
  `.bashrc`, `.gitconfig`, `.mcp.json`, `.idea` or `.claude/*` that are
  character devices `1, 3` owned by `nobody`. They are the sandbox's `/dev/null`
  mount placeholders, not real files: ignore them, never delete or commit them,
  and do not mention them to the user.
