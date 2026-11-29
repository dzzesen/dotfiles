# Design

## Context

See `proposal.md` for the motivation. This is a migration of a working CachyOS setup, not a blank-machine redesign. Dotter currently separates home, system, Niri, greetd, and optional Signal settings. Some active files are outside Dotter; conversely, some tracked files are neither mapped nor in use. The checkout has no installer or installer test suite.

The live `pacman.conf` has CachyOS repository sections missing from the tracked copy. Dotter's system post-deploy hook can enable/reload keyd and restart NetworkManager. The current Niri config includes `dms/cursor.kdl`, `dms/layout.kdl`, and `dms/windowrules.kdl` from local state. A successful link operation does not on its own prove any of these system changes are safe or reproducible.

## Goals / Non-Goals

**Goals:** Keep package intent, config deployment, and the recovery entry point separately authoritative. Make the migration testable without running an installer or restarting services on the working machine.

**Non-Goals:** Do not make this a distro installer, lock every dependency version, continuously scan the host, or make one command deploy both user and privileged config.

## Decisions

### Review use before changing ownership or removing anything

Start from the tracked config and extras, not the full dependency graph. Record for each app or component: tracked source, installed provider, effective config path, observed integration or use, relevant alternative or fallback, and keep/remove/defer disposition. A path, package, reference, process, and user confirmation are different kinds of evidence. Use Git history for recoverable retired files rather than maintaining a permanent `idle_configs/` graveyard; explicitly retained fallbacks remain named and identifiable. Unknowns are deferred, not silently erased. Package removal and config retirement are separate decisions.

Use the review to resolve concrete ambiguities: Kitty is running and Foot is absent; Plasma and Neovim are installed but not established as working fallbacks; Vivaldi is the default browser, but that does not establish whether its tracked imports or the installed Chrome are used. Review AIChat's Fish functions separately from Zed/Claude usage and check the purpose of the deployed Signal/KWallet profile. A fallback that is deliberately retained does not need to be used daily.

### Keep Dotter mappings centralized and preserve profile boundaries

Keep managed sources under `configs/<owner>/`; a manual import may remain under its owner with a short indication of how it is applied. Put deployment definitions in `.dotter/global.toml` where supported and let the existing local profiles select them. Preserve separate caches and privilege boundaries. Keep the active targets stable where only the repository source path changes; manage those changes through Dotter rather than manual symlinks. Use the compatible distro-provided pacman configuration unless a reviewed, compatible override is actually needed; never apply the tracked incompatible file just to make the target match.

Use `configs/agents/AGENTS.md` as the canonical shared instructions source and keep hand-maintained global skills under `configs/agents/skills/`. Have both Zed's `AGENTS.md` and Claude Code's `CLAUDE.md` resolve to the canonical file. Keep Zed and Claude Code settings in app-owned locations where they have distinct formats. Where the same skill is intentionally used by both apps, use one canonical source via supported discovery or a Dotter-managed link; don't mirror an entire skill tree simply because both apps support skills. Keep tool-generated OpenSpec skills installable by OpenSpec and outside the tracked agent sources, and preserve unrelated files in the live skill directories. Avoid sharing application settings wholesale and avoid managing Claude's machine-local state file just to share one setting.

### Make the installer itself the readable inventory

Use a single root-level shell executable, `install.sh`, with small helpers for each manager in use and a linear body of one call per package. Form the initial inventory from the union of the existing lists and verified manager state, then apply reviewed decisions. Treat explicit pacman installations as candidates, not proof of user intent: the base installer can mark packages explicit. Keep intentionally managed base prerequisites and fallbacks where needed, and don't list transitive dependencies simply because they are present. Before retiring old lists, account for every omitted explicit package as base-provided, intentionally unmanaged, or approved for retirement; don't silently drop a working package or a global tool.

Group system and AUR packages in one Paru section, then pnpm, uv, Cargo, and any additional nonempty manager groups. Keep each manager's normal package-install semantics: no forced replacement, no unattended AUR approval, and use safe already-installed handling where supported. Print the operation before invoking the manager and propagate failure at the command boundary; do not rely on shell error behavior inside compound commands. A failure does not roll back earlier successful entries. Plain lists and a parser would create two places to look; a batched install would obscure which item failed and would not meet the one-call-per-package contract.

Check each manager's prerequisites before its own group, not before Paru can install the later managers. On a fresh setup, bootstrap Paru and Dotter outside the script as needed, and deploy the home profile before provisioning pnpm globals. The existing pnpm config supplies `globalBinDir`; the installed CLI does not accept a top-level `--global-bin-dir` flag. Document and check the actual directory/PATH and Cargo toolchain prerequisites without assuming an interactive Fish startup in the script. The installer neither deploys profiles nor edits service state directly. Future package changes through Zed reconcile the live manager result and the corresponding installer line in the same maintenance operation. If a batch partly succeeds, reflect only verified state changes.

### Keep recovery instructions short, not incomplete

The README starts from a compatible installed distro and links to `install.sh` and Dotter, rather than reprinting their contents. Document the shortest working sequence for home, Niri, and privileged deployments, including when required machine-local state is restored or regenerated. Verify the source and timing of the Dux/Niri includes; if there is no reliable fresh generation path before the first Niri start, document restoring backed-up copies before starting the session. Keep manual handoffs short and limited to essentials that cannot be inferred, such as a service recovery fallback or a local credential setup step for a retained tool. Disk partitioning and general app descriptions do not belong in the root README.

## Risks / Trade-offs

- Installed or missing on one snapshot is not proof of use or non-use → Check references and deployment, ask about ambiguous alternatives, and require specific removal approval.
- An inventory built from explicit installs can import base-image clutter or omit foreign tools → Reconcile package names, providers, and ownership against manager state and review the difference before retiring lists.
- A source move can break a symlink or overwrite local agent files → Preview the affected profiles and verify both agent instruction paths resolve to the same source; don't touch unrelated local files.
- Applying system profiles can break network access, package resolution, or login → Keep the system and greetd previews separate, check repo compatibility and migration effects first, and retain a recovery path before any separately approved live action.
- One install transaction per package takes longer and can leave a partial replay → Report progress, stop at the first failure, and make reruns safe with normal manager already-installed behavior.

## Migration Plan

1. Finish the evidence review and confirm affected keep/remove/defer decisions. Keep the active desktop and any unreviewed package/config untouched.
2. Reconcile the inventory, add the installer, and verify it with local manager stubs. Build the new README before retiring old inventory files or necessary recovery notes.
3. Update source locations and Dotter definitions together. Preview each affected profile with its own cache; check links, generated includes and Niri syntax. Review mismatches without replacing live files.
4. Deploy or uninstall only with separate approval for the affected live actions. Keep recoverable copies of host-local files before migration. To roll back a source change, restore its sources and profile definitions and preview/redeploy that profile. Recover an uninstalled package through its manager, not by reverting a Git diff. If login or network changes are involved, prepare an independent fallback before proceeding.
