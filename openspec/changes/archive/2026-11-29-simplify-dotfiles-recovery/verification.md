# Recovery verification and live review

The implementation was tested in a detached checkout and then transferred to the main checkout after the owner approved the home-profile migration. Only the home profile was applied live. No packages, MIME defaults, services, or privileged profiles were changed.

## Verified in the detached checkout

- The standalone installer contains 219 Paru entries, one pnpm entry, and four Cargo entries in order. The old inventories are gone. The executable passed shell syntax and ShellCheck. All seven isolated installer tests passed, covering success without the old lists, manager/group order, missing prerequisites, fail-fast behavior, and reruns. A mocked successful package maintenance operation updated the verified entry and a failed operation did not change it.
- A staged Dotter migration from the previous cache replaced both instruction links with links resolving to `configs/agents/AGENTS.md`, preserved separate app settings and generated/personal skills, and removed only the five retired AIChat/Fish links without replacing unmanaged state. Custom tracked skills stay in Zed; generated OpenSpec skills remain independently managed.
- Fresh home deployment supplied the intended pnpm global bin directory before tool provisioning. Stable Rust was verified as the Cargo prerequisite. The system, greetd, Niri, and Signal profiles use separate caches; staged privileged preview targets were redirected to a fixture with hooks disabled. Greetd rendered in the fixture; the system profile only targeted keyd and NetworkManager and did not touch the live `pacman.conf`. Its current effective `ParallelDownloads` value is `3`.
- Niri syntax passed with the three live includes copied into a fixture as a backup and restored to the documented paths. The two Vivaldi manual extras pass file-format checks. In a temporary XDG config, Dux Files handled folders, mpv handled WebM, and Loupe handled its 27 advertised image types without changing a pre-existing browser preference.
- Strict OpenSpec validation and `git diff --check` passed. The walkthrough used installed manager read-only queries, isolated stubs, and disposable Dotter targets, not a clean CachyOS installation.

## Read-only preview against the live home

After owner approval to preview only, ran Dotter `deploy --dry-run -v` from the original checkout against a copy of its actual home cache and the proposed mappings. Temporary source paths stood in for the new shared instructions, and all hooks were disabled. The preview reported two instruction links to retarget (`~/.config/zed/AGENTS.md` and `~/.claude/CLAUDE.md`) and five retired links to remove (three AIChat files and the Fish `ai` and `aia` functions), with no conflicts. The original cache and all 44 monitored live paths were unchanged.

## Approved live home migration

Repeated the dry run from the main checkout with the final instructions sources in place and the old sources still present. After the preview matched the approved scope, deployed only the home profile with hooks disabled. Both instruction links resolve to the shared `configs/agents/AGENTS.md` in the main checkout. The three AIChat links and both Fish shortcuts are gone; other monitored paths, including the unmanaged AIChat environment file and Claude state, remained unchanged. After transferring the remaining repository changes and removing the old sources, the normal home `dotter deploy --dry-run -v` was clean. Niri still validates; live Pacman still reports `ParallelDownloads = 3`.

## Deferred live work

- System and greetd deployments, and the live file defaults for Dux Files, mpv and Loupe, were not part of the approved handoff. Niri and Signal targets were not changed. A real reinstall or live smoke test should verify both kernel boot paths, package availability/builds, login and the spare-TTY fallback, and desktop opening behavior. The staged tests did not run privileged hooks.
- Live package uninstall and app-specific settings cleanup remain separate. Review the [retirement candidates](package-review.md#reconciliation-summary) and the [future Plasma/KWallet cleanup](config-audit.md#future-plasma-and-kwallet-cleanup). Preserve mpv as an intentional install and test Claude Desktop without the standalone CLI before removing the related packages. No user data was removed.
