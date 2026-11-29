# CachyOS dotfiles recovery

Start with a bootable, updated CachyOS install and working distro repositories. Choose kernels, matching graphics drivers, firmware, filesystem tools, and the boot manager during base setup. On the RTX 3050 laptop, keep `linux-cachyos` with `linux-cachyos-nvidia-open` and `linux-cachyos-lts` with `linux-cachyos-lts-nvidia-open`; verify both kernels boot. Keep the distro's `pacman.conf`. If needed, set `ParallelDownloads = 3` under its `[options]` section without replacing the file.

[`install.sh`](install.sh) is the package and global-tool inventory. [`configs/`](configs/) holds sources by owner; [`.dotter/global.toml`](.dotter/global.toml) maps those sources to targets. Each profile has its own selector and cache.

## 1. Bootstrap and restore user tools

Restore private backups (SSH keys and access config, work, and app data) separately. Bootstrap Git, Paru, and the AUR build tools if needed:

```sh
sudo pacman -Syu --needed base-devel git paru
```

Clone or restore this repository, then run the following from its checkout in a POSIX shell:

```sh
paru -S --needed dotter-rs rustup
```

```sh
rustup default stable
```

```sh
mkdir -p "$HOME/.local/bin"
```

```sh
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
```

Deploy home as your normal user **before** running the installer; the profile provides pnpm's `globalBinDir`. Review each preview, back up conflicting local files, and don't force replacements without checking them.

```sh
dotter deploy --dry-run -v
```

```sh
dotter deploy -v
```

```sh
./install.sh
```

The installer keeps earlier successes if a package fails. Fix the failure and rerun as your normal user. Once pnpm is installed, `pnpm bin -g` should report `~/.local/bin`. Stable is the recovery Rust toolchain; `mise` is for project-specific tools, not global defaults.

## 2. Restore the desktop and app preferences

Before the first Niri login, restore `cursor.kdl`, `layout.kdl`, and `windowrules.kdl` from a working session's `~/.config/niri/dms/` backup to the same path; they are required includes. Restore `~/.config/dms/settings.json` and `plugin_settings.json` if you want your Dux layout and widget preferences. Keep those backups outside Git.

```sh
dotter -l .dotter/niri.toml --cache-file .dotter/cache-niri.toml --cache-directory .dotter/cache-niri deploy --dry-run -v
```

```sh
dotter -l .dotter/niri.toml --cache-file .dotter/cache-niri.toml --cache-directory .dotter/cache-niri deploy -v
```

```sh
niri validate --config "$HOME/.config/niri/config.kdl"
```

For a fresh session, set file defaults as your normal user after installation. This leaves browser and non-image associations alone:

```sh
xdg-mime default dev.duxlabs.files.desktop inode/directory
```

```sh
xdg-mime default mpv.desktop video/webm
```

```sh
awk -F '[=;]' '/^MimeType=/{for (i=2; i<=NF; i++) if ($i ~ /^image\//) print $i}' /usr/share/applications/org.gnome.Loupe.desktop | xargs -r xdg-mime default org.gnome.Loupe.desktop
```

Vivaldi extras are manual: import the [Catppuccin theme ZIP](configs/vivaldi/themes/catppuccin.zip) in Vivaldi's Themes settings and restore the [settings export](configs/vivaldi/extensions/vimium-options.json) in Vimium's options.

For an existing Signal profile that requires KWallet 6, restore its wallet and use the optional Signal profile; don't switch credential backends as part of recovery.

```sh
dotter -l .dotter/signal-kwallet.toml --cache-file .dotter/cache-signal-kwallet.toml --cache-directory .dotter/cache-signal-kwallet deploy --dry-run -v
```

```sh
dotter -l .dotter/signal-kwallet.toml --cache-file .dotter/cache-signal-kwallet.toml --cache-directory .dotter/cache-signal-kwallet deploy -v
```

Restore Engram's `~/.engram/` and Zed's `~/.config/zed-secrets/sentry-token` from private backups. Restore Cloudflare, PostgreSQL, Tabularis, and project credentials separately if used. If using Engram in Claude, restore only the user-scoped entry in `~/.claude.json`: command `engram`, args `mcp`, `--tools=agent,admin`. Keep the rest of Claude's local state unmanaged. Regenerate OpenSpec's global skills with OpenSpec, not Dotter.

For local Ollama use, restore or fetch your models separately. Enable its service only when you want it running:

```sh
sudo systemctl enable --now ollama.service
```

## 3. Apply privileged profiles separately

Keep a spare TTY and a way to reconnect to the network. The system profile reloads the keyboard mapping and restarts NetworkManager when deployed. Preview first, check only the intended targets appear, and deploy only when it is safe to interrupt those services:

```sh
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system deploy --dry-run -v
```

```sh
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system deploy -v
```

For Dux Greeter, use a separate privileged profile after Niri validation, when the `greeter` account and `dms-greeter` are present. Back up an existing greetd config and review conflicts before replacing it.

```sh
sudo dotter -l .dotter/greetd.toml --cache-file .dotter/cache-greetd.toml --cache-directory .dotter/cache-greetd deploy --dry-run -v
```

```sh
sudo dotter -l .dotter/greetd.toml --cache-file .dotter/cache-greetd.toml --cache-directory .dotter/cache-greetd deploy -v
```

```sh
sudo systemd-tmpfiles --create dms-greeter.conf
```

When ready, enable greetd for the next boot. Resolve any competing display manager first without stopping the current session. If login fails, use another TTY to disable greetd and return to a text login.

```sh
sudo systemctl enable greetd.service
```
