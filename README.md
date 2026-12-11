# Arch Linux dotfiles recovery

Start with a bootable, updated Arch Linux install and working official repositories. Choose kernels, matching graphics drivers, firmware, filesystem tools, and the boot manager during base setup. On the RTX 3050 laptop, install `linux` with `nvidia-open` and `linux-lts` with `nvidia-open-lts`, plus `vulkan-radeon` for the integrated AMD GPU; verify both kernels boot. Keep the distro's `pacman.conf`. If needed, set `ParallelDownloads = 3` under its `[options]` section without replacing the file.

[`install.sh`](install.sh) is the package and global-tool inventory. [`configs/`](configs/) holds sources by owner. [`.dotter/global.toml`](.dotter/global.toml) maps user files; the commands below install system files as regular copies.

## 1. Bootstrap and restore user tools

Restore private backups (SSH keys and access config, work, and app data) separately. Install Git and the AUR build tools:

```sh
sudo pacman -Syu --needed base-devel git
```

Paru is not in the official repositories. Build it from the AUR as your normal user:

```sh
git clone https://aur.archlinux.org/paru.git "$HOME/paru"
```

```sh
makepkg -si --dir "$HOME/paru"
```

```sh
rm -rf "$HOME/paru"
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

Make Fish your login shell; it takes effect at your next login:

```sh
chsh -s /usr/bin/fish
```

### Sign in to GitHub CLI

After installing `github-cli`, sign in as your normal user. This uses GitHub.com and SSH for Git operations, without uploading another SSH key.

```sh
gh auth login --hostname github.com --git-protocol ssh --web --skip-ssh-key
```

Enter the one-time code in the browser and authorize GitHub CLI. If an organization shows **Grant** or **Request**, use it to grant or request access to its repositories. Verify sign-in:

```sh
gh auth status --hostname github.com
```

GitHub CLI credentials are machine-local. Keep them in the system keyring or the CLI's local configuration (`~/.config/gh/hosts.yml` by default); never put them in Git or chat. Start a new Claude Code session in a GitHub checkout and verify read-only PR access with `gh pr status`. If its sandbox blocks GitHub, the keyring, or the SSH agent, leave the sandbox policy unchanged until the specific failure is known.

## 2. Restore the desktop and app preferences

The home profile deploys the Niri config. Before the first Niri login, restore `cursor.kdl`, `layout.kdl`, and `windowrules.kdl` from a working session's `~/.config/niri/dms/` backup to the same path; they are required includes. Restore `~/.config/dms/settings.json` and `plugin_settings.json` if you want your Dux layout and widget preferences. Keep those backups outside Git, then validate the config:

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

The home profile configures Signal Desktop to use KWallet 6. If restoring an existing Signal profile, restore its wallet before opening Signal; don't switch credential backends as part of recovery.

Restore Engram memory by cloning the private `dzzesen/my-engram` repository to `~/dev/my-engram` and running `engram sync --import` inside it; the `engram-backup` skill keeps it current. Restore Zed's `~/.config/zed-secrets/sentry-host` and `~/.config/zed-secrets/sentry-token` from private backups. Restore the Cloudflare Tunnel token to `~/.config/cloudflared-secrets/tunnel-token` with mode `600`, and run the tunnel with `cloudflared tunnel run --token-file ~/.config/cloudflared-secrets/tunnel-token`; never pass the token on the command line. Restore Cloudflare, PostgreSQL, and project credentials separately if used. If using Engram in Claude, restore only the user-scoped entry in `~/.claude.json`: command `engram`, args `mcp`, `--tools=agent,admin`. Keep the rest of Claude's local state unmanaged. Regenerate OpenSpec's global skills with OpenSpec, not Dotter.

For local Ollama use, restore or fetch your models separately. Enable its service only when you want it running:

```sh
sudo systemctl enable --now ollama.service
```

## 3. Install system configuration

Run these from the checkout after installing packages. Each `install` command replaces its destination with a root-owned regular file. For later changes, edit the source in `configs/`, then rerun only the relevant install and service commands.

### Bluetooth

Arch does not enable Bluetooth by default. Enable the BlueZ service, then pair devices from the Dux Bluetooth menu:

```sh
sudo systemctl enable --now bluetooth.service
```

### Firewall

Arch does not enable UFW by default. Enable the service, then turn on the firewall with its default policy of denying incoming and allowing outgoing connections:

```sh
sudo systemctl enable --now ufw.service
```

```sh
sudo ufw enable
```

### Mirrors

Reflector refreshes `/etc/pacman.d/mirrorlist` using the packaged defaults in `/etc/xdg/reflector/reflector.conf`. Refresh it once now, then weekly with the timer:

```sh
sudo systemctl start reflector.service
```

```sh
sudo systemctl enable --now reflector.timer
```

### NetworkManager

This drop-in disables Wi-Fi power saving. Restart only when a brief network interruption is safe.

```sh
sudo install -D -T -o root -g root -m 0644 configs/networkmanager/conf.d/wifi-powersave.conf /etc/NetworkManager/conf.d/wifi-powersave.conf
```

```sh
sudo systemctl restart NetworkManager.service
```

### xremap

Dotter deploys the remaps and the Niri user service. The dedicated `xremap` group grants raw access to physical keyboards only; membership in `input` is not needed. Remaps apply across the Niri session, not at the greeter or in a TTY.

```sh
xremap --validate-config configs/xremap/config.yml
```

```sh
sudo groupadd -f xremap
```

```sh
sudo usermod -aG xremap "$USER"
```

```sh
sudo install -D -T -o root -g root -m 0644 configs/xremap/70-xremap.rules /etc/udev/rules.d/70-xremap.rules
```

```sh
systemctl --user enable xremap.service
```

Reboot so the udev rule and group membership take effect. After logging into Niri, confirm `systemctl --user is-active xremap.service` reports `active` and check the modifier remaps and Firefox tab shortcuts.

### greetd

Confirm Niri validates and the `greeter` account and `/usr/bin/dms-greeter` are present. Resolve any competing display manager before enabling greetd.

```sh
sudo install -D -T -o root -g root -m 0644 configs/greetd/dms.toml /etc/greetd/config.toml
```

```sh
sudo systemd-tmpfiles --create dms-greeter.conf
```

On first setup, enable greetd for the next boot:

```sh
sudo systemctl enable greetd.service
```

For later changes, reboot or log out of the graphical session and restart greetd from a separate TTY. Restarting it from the session it launched can end that session. If login fails, use a spare TTY to disable greetd and return to a text login.

```sh
sudo systemctl restart greetd.service
```
