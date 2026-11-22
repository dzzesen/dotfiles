## Packages you installed yourself (58, currently installed)

**Fonts / theming / shell**
| package | date |
|---|---|
| otf-myna (AUR) | 2026‑05‑23 |
| papirus-icon-theme | 2026‑05‑23 |
| starship | 2026‑05‑23 |
| lsd | 2026‑05‑23 |
| keyd | 2026‑05‑23 |
| ttf-hack-nerd | 2026‑06‑12 |
| dotter-rs (AUR) | 2026‑05‑23 |

**Wayland shell / login**
| package | date |
|---|---|
| noctalia | 2026‑11‑22 |
| umbriel | 2026‑11‑22 |
| greetd | 2026‑11‑22 |
| noctalia-greeter | 2026‑11‑22 |

**Browsers / chat / media**
| package | date |
|---|---|
| vivaldi | 2026‑05‑23 |
| telegram-desktop | 2026‑05‑23 |
| obs-studio | 2026‑05‑23 |
| slack-desktop (AUR) | 2026‑05‑23 |
| signal-desktop | 2026‑05‑24 |
| zoom (AUR) | 2026‑05‑26 |
| google-chrome (AUR) | 2026‑09‑21 |
| kdenlive | 2026‑05‑30 |
| libreoffice-fresh | 2026‑08‑03 |

**Dev / toolchain**
| package | date |
|---|---|
| rustup, uv, direnv, pnpm, cloudflared | 2026‑05‑23 |
| kitty, zed | 2026‑05‑23 |
| just | 2026‑06‑07 |
| neovim | 2026‑06‑08 |
| cmake, ninja, boost, minizip-ng, asio | 2026‑07‑04 |
| enet, gloox, miniupnpc, subversion, wxwidgets-gtk3, zip | 2026‑07‑13 |
| git-lfs | 2026‑07‑13 |
| shellcheck, ansible-lint | 2026‑07‑31 |
| ansible | 2026‑07‑28 |
| engram-bin (AUR) | 2026‑07‑21 |
| deno | 2026‑09‑01 |
| lldb | 2026‑09‑04 |
| mise | 2026‑10‑27 |
| postgresql | 2026‑10‑30 |
| joshuto (AUR) | 2026‑11‑16 |
| aichat | 2026‑11‑20 |

**Containers / VMs / networking / misc**
| package | date |
|---|---|
| podman, podman-compose | 2026‑05‑23 |
| proton-vpn-gtk-app | 2026‑05‑28 |
| ollama → later replaced by **ollama-cuda** | 2026‑05‑24 / 2026‑07‑25 |
| steam (3× install/remove, final 2026‑07‑22) | 2026‑06‑15 |
| widelands | 2026‑06‑30 |
| tabularis-bin (AUR) | 2026‑05‑28 |

**AUR/foreign ones (8, via paru):** `dotter-rs`, `engram-bin`, `google-chrome`, `joshuto`, `otf-myna`, `slack-desktop`, `tabularis-bin`, `zoom`

## Installed by you but since removed
`atuin-desktop-bin`, `obsidian`, `agentmemory`, `ratty`, `wondershaper-git`, `waydroid` + `python-gbinder`, `genymotion`, `rune-ide`, `px0-bin`, `delta-app-bin`, `ghostty`, `claude-code`, `claude-desktop`, `opencode`, `alacritty`, `cargo` (asdeps for building paru), `go` (asdeps for rune-ide).

## Notes / why not the naive list
- `libn`, `libnghttp2`, `nodejs`, `gcc`, `icu`, etc. are all `Install Reason: dependency` — right, they're not yours.
- `pacman -Qe` alone would be wrong: it lists ~200 packages because the Calamares installer used plain `-S`, marking its whole batch explicit. Example: **`bind`** is marked "Explicitly installed" with "Required By: None" but it was installed on 2026‑05‑23 18:55:08 inside the installer transaction as the provider for `dnsutils` — not by you.
- `firefox` (2026‑05‑23 18:58:33) and `cachyos-fish-config`/`cachyos-zsh-config` were separate ISO post-install steps, so I left them out of "yours".

**npm global (prefix `/usr/lib`)**
- `npm@12.2.2`, `node-gyp@13.1.0`, `nopt@10.0.1`, `semver@7.8.6` — all part of the npm install itself, nothing user-installed on top.

**pnpm global** — none ("No global packages found"). pnpm itself is installed, but with zero global packages.

**cargo install** — 4 real binaries:
- `cargo-expand 1.0.124` → `cargo-expand`
- `cbindgen 0.29.0` → `cbindgen`
- `dioxus-cli 0.7.9` → `dx`
- `trunk 0.21.14` → `trunk`

These are the only "orphaned by pacman" entries so far — an `rm ~/.cargo/bin/{cargo-expand,cbindgen,dx,trunk}` (+ `~/.cargo/registry`) is the cleanup path, and they're all re-installable via `cargo install`.

**uv tool** — none installed (pipx-style tools would have shown here).

**mise** — command ran with exit 0 but printed nothing. That means mise is on PATH but has no tools active for this directory; it does *not* by itself prove `~/.config/mise/config.toml` is empty. If you want certainty I can check the global config file / `mise ls` without `--current`.

**flatpak** — not installed at all (program not found), so nothing to reconcile there.