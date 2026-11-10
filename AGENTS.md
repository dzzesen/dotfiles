# Agent Instructions

## Dotter

This repository uses Dotter to manage and deploy dotfiles.

- Edit configuration sources in this repository and use the mappings in `.dotter/global.toml`.
- Always use Dotter to deploy configuration files. Do not manually create symlinks with `ln -s` or copy files into their deployment targets.
- Run `dotter deploy --dry-run -v` before `dotter deploy -v` and review the proposed changes.
- Do not use `--force` to overwrite unexpected target files without explicit user approval. Preserve local changes and report deployment conflicts.
- Follow `README.md` for system deployment, which uses a separate profile and cache.

## Engram

Use Engram persistent memory for architectural decisions, project context, conventions, and non-obvious discoveries.

- Search Engram for relevant project memories before investigating code or making changes.
- Keep project observations scoped to `dotfiles`; use project discovery when the current project is uncertain.
- Save important decisions, fixes, configuration changes, and gotchas as work is completed. Include what changed, why, relevant repository-relative paths, and any lessons learned.
- Update outdated observations when practices change so future sessions do not follow superseded guidance.
- Treat repository files and verified current behavior as authoritative when memories are stale.
- If Engram tools are unavailable, state that limitation and continue using the repository context.
