# Package reconciliation review

This is evidence and decision tracking for task 1.3, not an install list. No package was installed or removed during this review.

## Local comparison

- The two tracked system inventories have 269 unique names (268 in `pacman.txt`, nine in `aur.txt`, eight overlaps). All 269 are still installed explicitly. Merge the lists into one Paru group. The eight overlap names are `dotter-rs`, `engram-bin`, `google-chrome`, `joshuto`, `otf-myna`, `slack-desktop`, `tabularis-bin`, and `zoom`.
- After Dux Files and Loupe were installed by the owner, `pacman -Qqe` reports 274 explicit packages and `pacman -Qqm` reports 11 foreign packages. The live-only explicit names are `claude-code`, `claude-desktop`, `dux-files-bin`, `loupe`, and `luciole-git`; `dux-files-bin` and `luciole-git` are foreign. `dux-greeter-bin` is the only name unique to the old AUR list; keep it for the active Dux Greeter.
- The local Pacman install history distinguishes the original CachyOS install, hardware selection, and KDE installer bundle from later explicit installs. The KDE bundle is not guaranteed on a minimal CachyOS base. Use this evidence to review omissions; do not equate all installer-selected packages with a confirmed base prerequisite. `tabularis-bin` is still installed and explicit; the local log has no matching install entry, but `installs.md` records it as a deliberate install.
- `installs.md` is historical. For example, it calls `ollama-cuda` the replacement, but the currently installed package is `ollama`. It also lists `claude-code` and `claude-desktop` as removed, yet both are now installed. Do not replay historical names just because they occur in that file.
- The config review settled `aichat` and `neovim` as omissions for the new installer and as candidates for separately approved live cleanup. It confirmed keeping `vim`, Plasma and KWallet for now, the optional Signal profile, and Vivaldi, Chrome, and Firefox. See [config audit](config-audit.md#owner-decisions).

## Live-only system packages

| Package | Evidence | Proposed recovery disposition | Owner decision |
| --- | --- | --- | --- |
| `claude-code` | Explicit CachyOS package; `/usr/bin/claude` is installed. The owner confirms Claude Desktop uses the tracked Claude Code settings. | Omit the standalone CLI from recovery; queue live removal separately. Keep the settings, shared instructions, and Dotter targets. | Confirmed. No live uninstall; verify Desktop's Code sessions still work when the standalone CLI is later removed. |
| `claude-desktop` | Explicit CachyOS package; observed running. It is distinct from `claude-code` and can use either GNOME Keyring or KWallet. | Keep using Paru. | Confirmed. Keep installed and include in recovery. |
| `dux-files-bin` | Explicit foreign package; owns `/usr/bin/dfiles` and `dev.duxlabs.files.desktop`, now the default for `inode/directory`. | Keep using Paru. | Confirmed as the intended file manager. |
| `luciole-git` | Explicit foreign package and the former directory default; no installed package lists it as required or optional. | Omit from recovery; queue uninstall and config cleanup separately. | Confirmed. |
| `loupe` | Explicit sync-repository package, installed by the owner; provides `org.gnome.Loupe.desktop`. | Keep using Paru. | Confirmed as the intended image viewer. |

`dolphin`, already in `pacman.txt`, is also approved for omission and separately queued live cleanup. No installed package lists it as required or optional. Dux Files is already the default, so no default switch was performed.

Keep the explicitly installed `ollama` package. Its local service is active and enabled, and Zed has an Ollama integration. Do not reinstate the historical `ollama-cuda` entry or change the service; AIChat's retirement does not retire Ollama.

Omit `nano`, `nano-syntax-highlighting`, `micro`, `cachyos-micro-settings`, and `kate` from recovery. The companion packages depend on their corresponding editor. No app-owned config is tracked for any of these editors. Queue live uninstalls and app-specific config cleanup (including `~/.config/micro/` and `~/.config/katerc`) for later. Check the separate Kate data directory for user/session data before any cleanup; do not delete documents or shared KDE settings. Keep Vim and Zed.

Omit `konsole` from recovery and queue its live uninstall for later. Neither Plasma nor any installed package requires Konsole; its only optional reverse dependencies, Dolphin and Kate, are also queued for removal. Keep Kitty. No Konsole config cleanup was approved.

Omit `steam` and `widelands` from CachyOS recovery and queue both live uninstalls separately. Preserve all game data and Windows installations. Do not explicitly replay the Steam-related 32-bit graphics packages (`lib32-nvidia-utils`, `lib32-vulkan-icd-loader`, `lib32-vulkan-radeon`); leave 32-bit provider selection to applicable hardware/app setup. Local metadata lists Steam as a consumer of all three, but no live driver or library uninstall is authorized and other consumers must be checked later.

Keep `obs-studio` in recovery. Omit `kdenlive` and queue its later live uninstall; preserve all projects and local app data. Omit `haruna` and queue its later live uninstall, but add `mpv` as an intentional Paru entry. `mpv` is currently a dependency via `mpvqt` → Haruna and is already the default for common local video formats. Keep mpv installed explicitly before considering any live dependency cleanup. Set `video/webm` to `mpv.desktop` as a recovery preference; the desktop entry advertises WebM, and Firefox remains the current live association until separately changed.

Add `loupe` as an intentional Paru entry and omit `gwenview`; queue Gwenview's uninstall separately. Local repo metadata confirms Loupe is available. When configuring recovery defaults, use Loupe for the image MIME types advertised by its installed desktop entry. Keep Chrome as a browser, Dux Files as the folder handler, and leave non-image associations untouched. The installed entry is `org.gnome.Loupe.desktop`. No live associations have been changed by this work.

## Global tools

| Manager | Live comparison and proposed disposition |
| --- | --- |
| pnpm | The only global entry, `@fission-ai/openspec`, matches `packages/pnpm.txt`; keep it. The deployed `globalBinDir` resolves to `~/.local/bin`. |
| uv | `uv tool list` is empty, matching the list. The Pacman `uv` package is not a `uv tool install` entry. |
| Cargo | All four tracked crates match `cargo install --list`: `cargo-expand`, `cbindgen`, `dioxus-cli`, and `trunk`. No live-only crate. The owner confirmed all four should be kept in recovery. |
| npm | No user-global entries at the tracked `~/.local` prefix. All four `/usr` entries (`npm`, `node-gyp`, `nopt`, `semver`) are Pacman-owned. Zed's system package already requires `npm`, which provides the `npx` used by its MCP configuration; do not duplicate those entries in an npm group. |
| mise | The globally configured set is empty. The locally installed Node versions `24.22.1` and `26.7.0`, Python versions `3.11.18`, `3.14.10`, `3.15.2`, and uv `0.13.6` are not active for dotfiles. The owner confirmed project-only mise: keep the system `mise` package but do not replay those local runtimes or add any global mise entries. |
| rustup | Stable is installed and default, and nightly is installed. The owner confirmed stable-only recovery; projects may request nightly separately. Document stable toolchain bootstrap before Cargo as needed. Do not uninstall the live nightly toolchain. |

The owner confirmed that `nodejs`, `pnpm`, `python`, `uv`, and `rustup` are intentional system tools, each with one Paru line. All five are already Pacman-owned on the current host. Include `nodejs` explicitly even though it is currently a dependency; the other four are already in the tracked system list. This does not change pnpm's management of OpenSpec or Rustup's stable toolchain setup.

Flatpak and pipx are not available on PATH. No system package disposition in this review approves running an uninstall.

## Base system decisions

- Keep kernel and hardware-driver selection outside `install.sh`. On the RTX 3050 laptop, the current main and fallback pairs are `linux-cachyos` with `linux-cachyos-nvidia-open`, and `linux-cachyos-lts` with `linux-cachyos-lts-nvidia-open`. Include these in the README as a hardware-specific handoff, not a universal package list: choose matching modules and verify both kernels boot before relying on the fallback. The headers `linux-cachyos-headers` and `linux-cachyos-lts-headers` follow the chosen kernel/module-build setup rather than being universal installer entries. The live host is untouched. Review graphics userspace and application/Steam requirements separately.
- Omit `refind-btrfs` from recovery and its README at the owner's request; queue only the live helper uninstall for separate cleanup. Its service was disabled and no other packaged unit or Pacman hook was found. Existing EFI entries were not inspected (permission denied). Do not remove rEFInd, edit the boot menu, or touch Btrfs data as part of this decision.
- Omit `snapper` and `btrfs-assistant` from recovery and queue both live uninstalls for separate cleanup. Keep `btrfs-progs` with the Btrfs base system. This decision does not authorize deleting any existing snapshots or modifying filesystems.
- Leave Plymouth and its current boot setup intact. Treat `plymouth`, `cachyos-plymouth-bootanimation`, `cachyos-plymouth-theme`, and `plymouth-kcm` as base-profile choices rather than installer entries. The live initramfs hook and `splash` boot flag are in use. No Plymouth uninstall is queued.
- A compatible installed CachyOS base and an AUR build environment are prerequisites. Local `pactree -ul base` and `pactree -ul base-devel` account for redundant explicit `base`, `cryptsetup`, `device-mapper`, `e2fsprogs`, `base-devel`, `diffutils`, `perl`, `sudo`, `texinfo`, and `which` entries as base/bootstrap-provided. Document `base-devel` as part of Paru bootstrap. `python` also appeared in the dependency tree but stays explicit by owner choice. No live removals are queued for base/bootstrap-provided entries.
- The recovery script starts after the system is bootable. Leave `refind` and `efibootmgr` to the chosen UEFI setup, and leave the CachyOS keyring and mirrorlist packages to the installed distro and its architecture. Keep firmware, AMD microcode, and hardware-specific graphics userspace with the matching hardware setup. The current NVIDIA modules require an exact matching `nvidia-utils` version, so do not install it as a universal, independent entry. Optional applications and desktop components still undecided are carried forward at the owner's request, including the Plasma fallback; this is not a decision to uninstall or omit them later.

## Reconciliation summary

The following dispositions account for every omission from the live explicit set. Retain the remaining entries from the deduplicated system inventory and the confirmed live-only additions. Add `mpv` and `nodejs` intentionally: each is an installed dependency today, but the owner wants it directly available after recovery. No other dependency-only install has been copied to the inventory just because it is installed.

| Disposition | Packages |
| --- | --- |
| Approved retirement | `aichat`, `btrfs-assistant`, `cachyos-micro-settings`, `claude-code`, `dolphin`, `gwenview`, `haruna`, `kate`, `kdenlive`, `konsole`, `luciole-git`, `micro`, `nano`, `nano-syntax-highlighting`, `neovim`, `refind-btrfs`, `snapper`, `steam`, `widelands` |
| Base/bootstrap-provided | `base`, `base-devel`, `cachyos-keyring`, `cachyos-mirrorlist`, `cachyos-v3-mirrorlist`, `cachyos-v4-mirrorlist`, `cryptsetup`, `device-mapper`, `diffutils`, `e2fsprogs`, `perl`, `sudo`, `texinfo`, `which` |
| Boot/storage choice | `btrfs-progs`, `cachyos-plymouth-bootanimation`, `cachyos-plymouth-theme`, `efibootmgr`, `plymouth`, `plymouth-kcm`, `refind` |
| Hardware/application choice | `amd-ucode`, `lib32-nvidia-utils`, `lib32-vulkan-icd-loader`, `lib32-vulkan-radeon`, `libva-nvidia-driver`, `linux-cachyos`, `linux-cachyos-headers`, `linux-cachyos-lts`, `linux-cachyos-lts-headers`, `linux-cachyos-lts-nvidia-open`, `linux-cachyos-nvidia-open`, `linux-firmware`, `nvidia-prime`, `nvidia-settings`, `nvidia-utils`, `vulkan-radeon`, `xf86-video-amdgpu` |
