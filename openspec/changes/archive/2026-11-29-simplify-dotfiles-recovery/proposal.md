# Proposal

## Why

The repository mixes active configuration, old experiments, overlapping package lists, and recovery notes that disagree with the running system. Make it clear what this setup uses, where to change it, and how to restore it after a reinstall.

## What Changes

- Audit packages that have settings or extras in the repo. Compare tracked files, Dotter targets, installed packages, integration points, and known alternatives; ask the owner about unclear use and fallbacks. Remove configs or uninstall packages only after approval for the specific action.
- Give retained configs clear owners and make their deployment discoverable in Dotter. Keep only global agent settings and skills in the shared agent area, with one canonical source where Zed and Claude Code can consume the same file. Leave credentials, history, and project-level agent settings out of that area.
- **BREAKING**: Replace the package TXT inventories with one standalone install script. It doubles as the readable list of managed packages and global tools, with one helper call per package, ordered by manager. It reports each attempt and exits nonzero at the first failure. Update it in the same maintenance operation as successful package installs and removals made through the Zed agent.
- Reduce the root README to the recovery entry points, deployment commands, and a short layout note. Preserve only necessary recovery information that cannot be inferred from tracked config or the installer.
- Use the current CachyOS setup as the recovery baseline. Migrating to another distribution, repartitioning disks, and replacing the working desktop are out of scope.

## Capabilities

### New Capabilities

- `configuration-management`: Config ownership, shared global agent sources, review of stale configs, and safe Dotter deployment.
- `package-provisioning`: Authoritative, ordered, fail-fast installation of managed packages and maintenance of that inventory.
- `system-recovery`: A short, usable restore path from a compatible base system with necessary prerequisites and local-state handoffs.

### Modified Capabilities

None.

## Impact

- `configs/`, `idle_configs/`, and `.dotter/`: config ownership, mappings, and review of obsolete files. Preserve the distinction between user and privileged deployment and retain files needed by supported fallbacks.
- `packages/` and `installs.md`: reconcile live inventory before retiring duplicate or historical package records. The replacement entry point is `install.sh`.
- `README.md`: replace the long runbook with the dotfile recovery path and any essential references.
- Live system: no package, service, session, or privileged config changes are authorized by this proposal. Approved cleanup and deployment are separate from read-only inventory and validation.
