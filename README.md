# CachyOS reinstall runbook

This repository is the source of truth for the new machine. The README is the procedure: back up, install Windows and CachyOS, restore the dotfiles, install packages, and finish the desktop.

## Target system

| Part | Choice |
|---|---|
| Boot | UEFI, rEFInd with the Catppuccin rEFInd theme |
| OS | Windows 11 in 300 GB, CachyOS on the rest of the single NVMe |
| Compositor | Niri |
| Shell | Dux Shell |
| Greeter | Dux Greeter on greetd |
| Theme | Catppuccin Mocha Green |
| Desktop | KDE Plasma is not installed |
| Data dirs | Default XDG dirs plus `~/dev` and `~/notes` |

Package and tool inventories live in `packages/`.

## Repository layout

| Path | Purpose |
|---|---|
| `configs/` | Dotter-managed configuration sources |
| `.dotter/` | Dotter profiles and caches |
| `packages/` | Installed packages, AUR packages, and tool-manager lists |
| `AGENTS.md` | Agent rules for this repository |

## 1. Before wiping the current system

### 1.1 Back up data

Copy these to an external drive. `~/dev` alone is about 65 GB.

- `~/dev`
- `~/notes`
- `~/pics` (becomes `~/Pictures`)
- `~/vids` (becomes `~/Videos`)
- `~/mmm`
- `~/locations` (review first)
- `~/.ssh`
- `~/.cloudflared`
- `~/.engram`

If you want to keep your Dux preferences, back up `~/.config/dms/settings.json` and `~/.config/dms/plugin_settings.json`. Do not back up clipboard history; it may contain secrets.

### 1.2 Snapshot Engram

```sh
sqlite3 ~/.engram/engram.db "PRAGMA wal_checkpoint(TRUNCATE);"
```

```sh
git -C ~/.engram add engram.db
```

```sh
git -C ~/.engram commit -m "snapshot memory db before reinstall"
```

```sh
git -C ~/.engram push
```

### 1.3 Save credentials

Store these in the password manager:

- SSH private keys and passphrases
- Sentry token from `~/.config/zed-secrets/sentry-token`
- Ollama key from `~/.config/aichat/.env`
- Cloudflare Access tokens from `~/.cloudflared`
- PostgreSQL credentials from `~/.pg_service.conf`
- Tabularis connections from `~/.config/tabularis/connections.json`
- Project `.env` files: `~/dev/birthdaybot/.env`, `~/dev/birthdaybot_slack_free/.env`, `~/dev/timebot/.env`

Fix the `aichat` file mode before copying it:

```sh
chmod 600 ~/.config/aichat/.env
```

### 1.4 Prepare install media

- Windows 11 USB created with the official Media Creation Tool.
- CachyOS ISO written to a second USB with `dd` or Ventoy.
- Two USB drives are simpler than reusing one.

### 1.5 Record firmware state

Open the firmware setup and note the current Secure Boot state and boot order. Install Windows with the firmware defaults (Secure Boot enabled). Disable Secure Boot only after Windows is installed and before booting the CachyOS ISO; rEFInd and the NVIDIA modules are simpler without it. If Secure Boot must stay enabled, the bootloader and modules need signing, which is out of scope here.

## 2. Partition the disk and install Windows first

The single NVMe is wiped. Windows goes first so it creates its own boot entries, then CachyOS uses the remaining space.

### 2.1 Create the layout in the Windows installer

At the Windows setup screen press `Shift+F10` to open a command prompt. Start Diskpart:

```cmd
diskpart
```

Then run these commands one at a time, verifying the disk number with `list disk` first:

1. `list disk`
2. `select disk 0` (confirm this is the 477 GB NVMe)
3. `clean`
4. `convert gpt`
5. `create partition efi size=1024`
6. `format quick fs=fat32 label="ESP"`
7. `create partition msr size=16`
8. `create partition primary size=307200`
9. `format quick fs=ntfs label="Windows"`
10. `exit`

The 1 GiB ESP is deliberate: Windows would create a 100 MB ESP, which is too small for rEFInd, the Catppuccin theme, and CachyOS kernels. The remaining space stays unallocated for CachyOS.

### 2.2 Install Windows

Select the 300 GB NTFS partition as the install target. Do not let Windows create additional partitions.

### 2.3 Windows first boot

Run these in an elevated PowerShell:

```powershell
powercfg /h off
```

```powershell
Get-BitLockerVolume
```

If BitLocker is on, suspend it or store the recovery key in the password manager before touching the disk again. Disable Fast Startup in the power settings as well.

Install updates and the HP/NVIDIA drivers, then shut down.

## 3. Install CachyOS

Boot the CachyOS ISO in UEFI mode.

### 3.1 Installer choices

- Language: English.
- Locale: `en_US.UTF-8`.
- Timezone: `Asia/Ho_Chi_Minh`.
- Keyboard: `us`.
- User: `dzesen`.
- Desktop: choose the minimal/no-desktop option. Niri and Dux are installed after the base system.
- Kernel: `linux-cachyos` plus the NVIDIA open modules for the RTX 3050. Keep `linux-cachyos-lts` as a fallback.
- Swap: zram, the CachyOS default.

### 3.2 Partitioning

Use manual partitioning:

- Mount the existing 1 GiB ESP at `/boot` and **do not format it**. It contains the Windows bootloader.
- Create a btrfs partition in the remaining unallocated space.
- Use the same subvolume layout as the old system: `@`, `@home`, `@root`, `@srv`, `@cache`, `@tmp`, `@log`.
- Mount `@` at `/`, `@home` at `/home`, and the others at their paths.
- Enable compression (`zstd:1`) and `noatime`.

Verify the device names before confirming:

```sh
lsblk -f
```

### 3.3 Bootloader

Install the temporary bootloader the installer offers (systemd-boot or GRUB). rEFInd is installed from the running system in section 5.

Finish the install and reboot.

## 4. First boot and dotfiles

### 4.1 Base checks

```sh
timedatectl
```

```sh
localectl status
```

```sh
sudo pacman -Syu
```

Create the two extra work directories and regenerate the default XDG layout:

```sh
mkdir -p ~/dev ~/notes
```

```sh
xdg-user-dirs-update
```

### 4.2 Restore SSH access

Restore `~/.ssh` from the password manager or the external drive, including `~/.ssh/config` and `~/.ssh/rt_bastions`.

```sh
chmod 700 ~/.ssh
```

Restrict everything under it:

```sh
chmod -R go-rwx ~/.ssh
```

### 4.3 Clone the repository

```sh
mkdir -p ~/dev
```

```sh
git clone ssh://git@codeberg.org/dzesen/dotfiles.git ~/dev/dotfiles
```

### 4.4 Install packages

Package and tool inventories live in `packages/`. Installation from these lists is manual for now; the install script will return later.

| File | Contents |
|---|---|
| `packages/pacman.txt` | Explicitly installed packages (`pacman -Qqe`). Dependencies are resolved by pacman. |
| `packages/aur.txt` | Foreign/AUR packages (`pacman -Qqem`). |
| `packages/cargo.txt` | Global cargo tools. |
| `packages/npm.txt` | Global npm tools. |
| `packages/pnpm.txt` | Global pnpm tools. |
| `packages/uv.txt` | uv tools. |
| `packages/mise.txt` | Global mise tools. |

Add a tool to the matching file when you install one. `configs/fish/config.fish` adds both `~/.cargo/bin` and `~/.local/bin` to `PATH`.

### 4.5 Deploy user dotfiles

Review the dry run first:

```sh
dotter deploy --dry-run -v
```

```sh
dotter deploy -v
```

Conflicts are expected for files the packages created, for example `~/.config/kitty/kitty.conf`. Review each one. Do not use `--force` unless the target contains nothing you want to keep.

#### Claude Code: Engram MCP server

`~/.claude.json` is machine-local state (auth, history, per-project data), so it is not managed by Dotter. Register Engram there at user scope with the same arguments Zed uses in `configs/zed/settings.json`:

```sh
claude mcp add --scope user engram -- engram mcp --tools=agent,admin
```

This adds the following to the top-level `mcpServers` in `~/.claude.json`:

```json
"engram": {
  "type": "stdio",
  "command": "engram",
  "args": ["mcp", "--tools=agent,admin"],
  "env": {}
}
```

Restart Claude Code (or the Claude desktop app) and check with `claude mcp list`.

### 4.6 Deploy system dotfiles

```sh
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system deploy --dry-run -v
```

```sh
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system deploy -v
```

### 4.7 keyd

```sh
sudo systemctl enable --now keyd
```

```sh
sudo keyd reload
```

The mapping swaps Alt and Super, so the physical Alt key is `Mod`. Verify it before changing any window-manager binding.

## 5. rEFInd with Catppuccin

### 5.1 Install rEFInd on the existing ESP

```sh
sudo refind-install
```

If rEFInd does not detect the ESP automatically, point it at the partition explicitly after confirming the device:

```sh
sudo refind-install --usedefault /dev/nvme0n1p1
```

### 5.2 Add the Catppuccin theme

Clone the theme repository somewhere temporary, then copy the Mocha variant into the rEFInd theme directory. Verify the directory layout inside the cloned repository before copying; the variant directory name has changed between releases.

```sh
git clone https://github.com/catppuccin/refind.git ~/Downloads/refind-theme
```

```sh
sudo mkdir -p /boot/EFI/refind/themes
```

```sh
sudo cp -r ~/Downloads/refind-theme/themes/mocha /boot/EFI/refind/themes/catppuccin-mocha
```

If the repository uses a different directory name, copy the Mocha directory that contains `theme.conf`.

### 5.3 Enable the theme

Add the include line to `/boot/EFI/refind/refind.conf`:

```ini
include themes/catppuccin-mocha/theme.conf
```

Recommended `refind.conf` settings:

```ini
timeout 5
use_nvram false
scanfor internal,external,optical,manual
```

`use_nvram false` keeps rEFInd from rewriting the firmware boot order on every boot.

### 5.4 Set the boot order

```sh
efibootmgr
```

Move the rEFInd entry to the front with `efibootmgr -o`, or select it once in the firmware menu. Confirm that both Windows Boot Manager and CachyOS appear in rEFInd.

## 6. Desktop: Niri, Dux Shell, and Dux Greeter

### 6.1 Deploy Niri and the Dux widget

The `niri` profile deploys the compositor config and the Dock on Focus plugin. Niri starts Dux Shell when you log in.

```sh
dotter -l .dotter/niri.toml --cache-file .dotter/cache-niri.toml --cache-directory .dotter/cache-niri deploy --dry-run -v
```

```sh
dotter -l .dotter/niri.toml --cache-file .dotter/cache-niri.toml --cache-directory .dotter/cache-niri deploy -v
```

```sh
niri validate --config configs/niri/config.kdl
```

Restore the Dux preferences you backed up before the first login. On a fresh setup, add Dock on Focus in **Dock → Apps & widgets** if you want the dock to appear briefly when focus changes.

### 6.2 Deploy the greetd config

The `greetd` profile deploys `configs/greetd/dms.toml` as `/etc/greetd/config.toml`. It runs Dux Greeter on VT 1.

```sh
sudo dotter -l .dotter/greetd.toml --cache-file .dotter/cache-greetd.toml --cache-directory .dotter/cache-greetd deploy --dry-run -v
```

```sh
sudo dotter -l .dotter/greetd.toml --cache-file .dotter/cache-greetd.toml --cache-directory .dotter/cache-greetd deploy -v
```

If Dotter reports a conflict on a fresh install, inspect and back up the existing `greetd` config before approving any forced replacement.

```sh
sudo systemd-tmpfiles --create dms-greeter.conf
```

### 6.3 GNOME Keyring PAM

If you use GNOME Keyring and it does not unlock on login, check whether the effective `greetd` PAM configuration includes these entries:

- `auth optional pam_gnome_keyring.so`
- `session optional pam_gnome_keyring.so auto_start`

### 6.4 Enable greetd

Keep a spare TTY available. Never stop the active display manager with `--now` while logged in.

```sh
sudo systemctl enable greetd.service
```

```sh
sudo systemctl disable getty@tty1.service
```

Reboot and confirm Dux Greeter can log you into Niri.

## 7. Catppuccin Mocha Green

### 7.1 kitty

Switch the include from `Catppuccin-Macchiato.conf` to the Mocha Green variant once it is added under `configs/kitty/`.

### 7.2 GTK, Qt, icons

Install the Catppuccin GTK theme and cursors from the curated AUR list, then set them in `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini`. Set Papirus folder color to green with `papirus-folders`.


## 8. Restore credentials and app data

- `~/.config/aichat/.env` from the password manager.
- `~/.config/zed-secrets/sentry-token` from the password manager.
- `~/.pg_service.conf` from the password manager.
- `~/.config/tabularis/connections.json` from the password manager.
- `~/.cloudflared` tokens from the password manager.
- Project `.env` files: `~/dev/birthdaybot/.env`, `~/dev/birthdaybot_slack_free/.env`, and `~/dev/timebot/.env`.
- Sign in to Vivaldi, Chrome, Telegram, Signal, Slack, Zoom, Proton VPN, and Steam on Windows.

## 9. Verification checklist

- rEFInd starts and lists both Windows and CachyOS.
- Windows boots from rEFInd.
- Dux Greeter starts on greetd and logs into Niri.
- Dux Shell starts, and polkit authentication and file pickers work.
- Audio, Wi-Fi, Bluetooth, brightness, and volume keys work.
- `nvidia-smi` reports the RTX 3050; the AMD iGPU drives the desktop.
- keyd mapping: Caps Lock behaves as Ctrl/Esc, Alt and Super are swapped.
- `git`, `ssh -T git@codeberg.org`, `zed`, `fish`, `starship`, `lsd` work.
- `rustup`, `uv`, `pnpm`, `mise`, `podman`, `psql`, `aichat`, `engram` work.
- `cargo install --list`, `npm ls -g --depth=0`, `pnpm ls -g --depth=0`, and `uv tool list` show the recorded tools.
- `~/.cargo/bin` and `~/.local/bin` are on `PATH` in fish.
- GNOME Keyring unlocks at login and Chromium browsers use libsecret.
- `dotter deploy --dry-run -v` is clean.

## 10. Troubleshooting

### Greeter fails

Switch to a TTY with `Ctrl+Alt+F2`, then disable greetd and enable a text login:

```sh
sudo systemctl disable greetd.service
```

```sh
sudo systemctl enable --now getty@tty1.service
```

### rEFInd shows no CachyOS entry

Check that the kernel and initramfs are on the ESP, then reinstall rEFInd. `refind-btrfs` can also regenerate snapshot entries.

### No NVIDIA driver

```sh
sudo chwd -a
```

### keyd locks the keyboard

Use an external keyboard or a TTY, fix `/etc/keyd/default.conf`, then reload keyd.

### Roll back a btrfs snapshot

Boot a snapshot from the rEFInd menu, or use `snapper` from a live USB. The old system did not have a snapper config, so create one on the new system before relying on rollbacks.
