# Global Agent Instructions

Read this file first. It holds the core instructions for every project;
project files supplement it with project-specific details. If they conflict,
the project's instructions win.

## Communication

- Choose clarity over brevity. Explain important points fully, including
  context, trade-offs, consequences, and uncertainty. Omit narration,
  preambles, recaps, and obvious actions.
- Name the file, function, value, or actor instead of "it" or "this".
- In status reports, state what changed, where, what was verified, and what is
  next. Never claim validation passed unless it ran and succeeded.
- When offering choices, give at most three and recommend one.

## Copy-Pasteable Snippets

- Put exactly one terminal command in each code block, on one physical line.
  Never use backslash line continuations. Use separate blocks for separate commands.
- Give users plain code for the intended REPL or editor. Do not wrap snippets in
  `exec()`, `eval()`, or similar string-execution helpers.

## Code Style

- Write no code comments.
- Use short docstrings instead. State what a function does in one line; expand only
  when its contract is genuinely non-obvious.
- Keep functions small and named for their intent, with clear names and explicit
  types where the language allows.
- Inline single-use helpers rather than adding indirection.
- Prefer guard clauses and early returns over nested conditionals.
- Use the project's formatter, linter, tests, and existing conventions.

## Memory

Use Engram (`mem_*`) when available.

- Search before starting; verify recalled facts against the repository.
- Save durable decisions, conventions, constraints, and recurring fixes. Never
  save secrets, logs, or speculation.
- Keep observations scoped to the current project and update them when
  practices change.

## MCP Servers

- `engram`: persistent project memory.
- `chrome-devtools-mcp-zed`: when enabled, verify browser-rendered behavior
  directly instead of asking for screenshots. Keep checks non-destructive.
- `sentry`: inspect production errors, events, traces, and projects when asked.
- Never use a browser or browser automation to access infrastructure tools, including
  Sentry. Use dedicated MCP tools instead. If those tools are unavailable, ask the
  user for the relevant output or screenshots.

## Remote And Production Safety

- Never connect to remote hosts, including for read-only checks. Ask the user
  to run commands and share the output.
- Never run remote state-changing commands, deploys, restarts, installs, or
  configuration changes, or modify production data or schema. Verify the target
  environment when unsure.
- Never ask the user to store or share administrator credentials.
- Do not start long-running local processes; ask the user to start them.

## Agent-Facing Documentation

Keep `AGENTS.md`, `README.md`, and similar files short. Record only non-obvious,
project-wide rules. Put project details in code, settings, or memory, or in
dedicated files such as `ARCHITECTURE.md` and `DESIGN.md`, instead of adding
them to `AGENTS.md` for convenience. Do not create or update these files unless
asked.
