# Agent Instructions

## What this repository is

This repository is the canonical description of this machine's working environment: its configuration, the software it is expected to run, and the procedure for rebuilding it. It aims to be reproducible on any reasonable machine, with as little post-install work and as few open questions as possible about what the system contains.

It exists for three purposes:

1. **Fast recovery.** Reinstalling the system and getting back to work should be a short, documented procedure rather than a reconstruction from memory.
2. **Configuration management.** The repository is the source of truth for configuration. Changes are made here first and then deployed to the system. When a system change cannot be expressed here yet, record it here in the same pass so the repository stays accurate.
3. **Knowledge base for agents.** The repository tells agents what the system is, what runs on it, which tools and conventions are in use, and where the boundaries are, so they can act without guessing.

Keep the repository small, explicit, and portable. Prefer documenting a machine-specific value over hiding it. When the repository and the live system disagree, treat verified live behavior as evidence and reconcile the repository deliberately. Secrets and machine-local state stay outside Git; the repository documents where they live and how to restore them.

## Dotter

This repository uses Dotter to manage and deploy dotfiles.

- Edit configuration sources in this repository and use the mappings in `.dotter/global.toml`.
- Always use Dotter to deploy configuration files. Do not manually create symlinks with `ln -s` or copy files into their deployment targets.
- Run `dotter deploy --dry-run -v` before `dotter deploy -v` and review the proposed changes.
- Do not use `--force` to overwrite unexpected target files without explicit user approval. Preserve local changes and report deployment conflicts.
- Follow `README.md` for system deployment, which uses a separate profile and cache.

## Packages

`install.sh` is the only managed package and global-tool inventory. For each approved install or removal through Zed, verify the resulting manager state and add or remove the entry in the same operation. If a command fails, report it; reflect only verified changes, including any successes in a partial batch.

## Engram

Use Engram persistent memory for architectural decisions, project context, conventions, and non-obvious discoveries.

- Search Engram for relevant project memories before investigating code or making changes.
- Keep project observations scoped to `dotfiles`; use project discovery when the current project is uncertain.
- Save important decisions, fixes, configuration changes, and gotchas as work is completed. Include what changed, why, relevant repository-relative paths, and any lessons learned.
- Update outdated observations when practices change so future sessions do not follow superseded guidance.
- Treat repository files and verified current behavior as authoritative when memories are stale.
- If Engram tools are unavailable, state that limitation and continue using the repository context.
