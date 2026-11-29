# Design

## Context

See `proposal.md` for the motivation and the archived `simplify-dotfiles-recovery` package review for the original retirement decisions. The current laptop already has `dux-files-bin`, `loupe`, and `mpv`; Dux Files is the folder default, Firefox handles WebM, and Chrome handles the common image types checked. Pacman marks `mpv` as a dependency of `mpvqt`, which Haruna uses. Claude Desktop and the standalone CLI are both installed; the absence of a package dependency from Desktop to the CLI is not proof of Desktop's runtime behavior.

`README.md` already describes the desired associations, and `install.sh` already keeps the replacements and omits the retirement candidates. Planning-time `pacman -R --print` returned only the named packages in each of the five proposed batches. Recheck that on the actual target just before every live transaction; the package database can change.

## Goals / Non-Goals

**Goals:** Make each batch independently reviewable, verify replacements in the user's session, and preserve a practical rollback for file defaults and package changes.

**Non-Goals:** Do not run the recovery installer over the live system, add a cleanup script, automate arbitrary orphan removal, deploy Dotter profiles, change boot/login settings, or remove app data. Leaving an unused dependency installed is preferable to expanding the uninstall scope.

## Decisions

### Use scoped user preferences, not a managed MIME file

Read the MIME list from the installed `org.gnome.Loupe.desktop`, select only advertised `image/*` types, and check that `mpv.desktop` advertises `video/webm`. Record the old associations and back up any user association file that will be edited, retaining whether it originally existed. Keep backups outside Git. Use the existing XDG association mechanism in the active user's session, not a global configuration file or a Dotter mapping that would take ownership of unrelated defaults. Compare the resulting effective mappings and check a representative local image and WebM through the user's normal file-opening flow. Preserve the existing Dux Files folder default and HTTP/HTTPS browser defaults. If a preference must be reverted, restore just the affected entries or use the backed-up file after confirming no unrelated changes occurred meanwhile.

### Remove exact packages, not their dependency closures

Verify and, if needed and approved, mark live `mpv` as explicitly installed before the Haruna batch; that changes only the package install reason and is not an installation or upgrade. Use plain Pacman removal with dependency checks, not recursive, cascade, or forced flags. Before each batch, check installed state, preview exact package names, review reverse dependencies and relevant optional integrations, and identify how to reinstall the packages if a retained app breaks. Present the resulting batch and obtain specific authorization before applying it locally. If a package is already absent, note it rather than attempting to remove it; if the preview or live confirmation changes scope, stop and review again. Do not assume a nonzero exit left the installed state untouched: query the package database and record verified outcomes only.

| Batch | Packages | Important checks |
| --- | --- | --- |
| Retired command-line apps | `aichat`, `neovim` | Confirm the migrated Fish shortcuts are absent and Vim and Zed remain usable. Check `cachy-update` / `pacman-contrib` editor behavior if configured to use Neovim; don't remove those tools. |
| File and media replacements | `luciole-git`, `dolphin`, `gwenview`, `haruna` | Verify Dux Files, Loupe, and mpv first. After removal, verify the same apps, effective defaults, and explicit `mpv` status; do not remove Plasma packages or shared KDE settings. |
| Other editors and terminal | `cachyos-micro-settings`, `micro`, `nano-syntax-highlighting`, `nano`, `kate`, `konsole` | Include the editor companion packages to satisfy the removal dependency checks. Verify Kitty, Vim, and Zed remain. |
| Video editor and games | `kdenlive`, `steam`, `widelands` | Keep OBS Studio, game libraries, saves, project files, Windows installations, and graphics packages. No recursive removal of Steam dependencies. |
| Standalone Claude Code | `claude-code` | Establish a working Claude Desktop Code session and a rollback source before removal. Keep `claude-desktop`, its settings, shared instructions, and local state; repeat the Desktop Code smoke test afterward with the standalone CLI absent. |

Package cleanup leaves user profiles and files alone. A later, separately approved settings cleanup can back up and retire identified app-owned config paths, but not histories, projects, credentials, or shared settings. Nothing here authorizes moving or deleting those paths. The existing `install.sh` remains authoritative for recovery; a planned omission is not evidence of a live removal.

## Risks / Trade-offs

- Session-specific precedence can mask an XDG change → Query effective associations in the user's session and open representative files; roll back the affected defaults if verification fails.
- Plain dependency checks do not detect every optional integration → Smoke-test the retained replacement before and after each relevant uninstall, especially Claude Desktop Code. Arrange reinstall availability before removal and stop if the check fails.
- Pacman removals can leave unneeded dependencies behind → Leave them for a separate, explicitly reviewed operation. Do not remove boot, storage, graphics, or credential packages in this pass.
- Deleting apparent leftovers can remove user state → Keep app config and data untouched during uninstall and separate any backed-up settings cleanup from this pass.

## Migration Plan

1. Snapshot local defaults and package state. Preview the new associations, then apply and verify them only after approval. Confirm mpv is explicitly retained before retiring Haruna.
2. Work through the five batches in order. Preview and approve each exact transaction, verify live package state and the relevant retained behavior, and pause if anything unexpected happens.
3. On failure, stop remaining batches. Restore affected MIME preferences or propose a separately approved reinstall from the recorded source, then repeat the smoke test. Close out with what actually changed and what remains deferred; reconcile `install.sh` only for verified outcomes that differ from its intended inventory.
