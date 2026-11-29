# Global Agent Instructions

Read this file first. It holds the core instructions for every project;
project files supplement it with project-specific details. If they conflict,
the project's instructions win.

## Diagrams

- Keep change-summary prose concise: cover what changed, why it matters, and any important risks or verification limits. Put workflow and implementation detail in the diagrams instead of repeating it in the text.
- Use a Mermaid sequence diagram for UI changes. Show the user action, the UI and backend participants, and the meaningful requests, responses, and alternative paths.
- Use a Mermaid class or component diagram for code changes. Name the changed classes, models, or modules, list their relevant fields and methods, and label their relationships. Show types and cardinality where they clarify the design. Omit unrelated members and inherited boilerplate.
- Include both diagrams when a change affects both UI behavior and code structure.

## Copy-Pasteable Snippets

- Put exactly one terminal command in each code block, on one physical line.
  Never use backslash line continuations. Use separate blocks for separate commands.
- Give users plain code for the intended REPL or editor. Do not wrap snippets in
  `exec()`, `eval()`, or similar string-execution helpers.

## Code Style

- Write no code comments. Tool directives are allowed when a diagnostic cannot be fixed in the current change: `# noqa: RULE`, `# type: ignore[code]`, `# ty: ignore[rule]`. Always name the specific rule.
- Use short docstrings instead. State what a function does in one line; expand only
  when its contract is genuinely non-obvious.
- Keep functions small and named for their intent, with clear names and explicit
  types where the language allows.
- Inline single-use helpers rather than adding indirection.
- Prefer guard clauses and early returns over nested conditionals.
- Use the project's formatter, linter, tests, and existing conventions.

## Commits

- Match the style of the repository's recent commits (`git log --oneline -20`):
  length, capitalization, tense, prefixes, and whether there is a body. If they
  are short and lowercase, keep yours short and lowercase.
- Describe only the change. Add no metadata: no `Co-Authored-By` or other
  trailers, no "Generated with" lines, no agent or tool attribution, no links,
  no emoji. The same applies to pull request descriptions.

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
