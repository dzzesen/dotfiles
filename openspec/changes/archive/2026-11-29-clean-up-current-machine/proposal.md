# Proposal

## Why

The recovery configuration now selects Dux Files, Loupe, and mpv and omits several retired apps, but those choices have not all been applied to the current CachyOS laptop. Bring the live user defaults and selected installed apps into line without removing fallbacks or user data.

## What Changes

- Keep Dux Files as the folder handler. Make Loupe the default for the image types its installed desktop entry advertises and mpv the default for local WebM files. Leave browser defaults and unrelated file associations alone.
- Verify the retained replacements before uninstalling the retired apps. Keep mpv explicitly installed independently of Haruna, and handle the standalone Claude Code CLI separately from Claude Desktop and its retained settings.
- Preview small uninstall batches, require approval of the actual transactions, and verify each result against the recovery inventory. Preserve user files, game data, settings, and credentials during package removal. Any requested app-specific settings cleanup is a separate scoped action with a backup, not automatic deletion.
- Leave boot and storage tools, snapshots, kernels, drivers, Plasma, KWallet, Signal's profile, and system and login-service configuration out of scope.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `configuration-management`: Require scoped, reversible file association changes and protect retained apps, dependencies, and local state during live package cleanup.

## Impact

- Current laptop: user-level file associations, Pacman's install reason for mpv, and specifically approved package transactions. No fresh install, broad dependency cleanup, or privileged Dotter deployment.
- Repository: `install.sh` already records the intended retained and retired packages. Change it only if a verified, approved result requires an inventory correction. No new installer or deployment profile is planned.
