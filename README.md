<img width=151 height=50 align=right src="https://archlinux.org/static/logos/archlinux-logo-dark-90dpi.ebdee92a15b3.png">

## Installation

These dotfiles use [Dotter](https://github.com/SuperCuber/dotter) for deployment.

Install paru package manager:
```bash
sudo pacman -S --needed base-devel
mkdir ~/Downloads
cd ~/Downloads
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

Install packages:
```bash
paru dotter-rs-bin       # dotfiles manager
paru keyd                # key remapper
paru otf-myna            # terminal font
paru papirus-icon-theme  # icon theme
paru fish                # shell
paru starship            # prompt
paru lsd                 # file listing
paru haruna              # kde video player
paru direnv              # environment variable manager
paru podman              # container runtime
paru podman-compose      # container orchestration
paru nix                 # package manager
paru npm                 # node package manager
paru rustup              # rust toolchain
paru uv                  # python package manager
```

Deploy user configs:
```bash
dotter deploy --dry-run -v
dotter deploy -v
```

Deploy system configs when needed:
```bash
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system deploy --dry-run -v
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system deploy -v
```

Undeploy user configs:
```bash
dotter undeploy -v
```

Undeploy system configs:
```bash
sudo dotter -l .dotter/system.toml --cache-file .dotter/cache-system.toml --cache-directory .dotter/cache-system undeploy -v
```

The system profile uses a separate Dotter cache so it does not conflict with the default user profile cache.

## Optional: Noctalia on Umbriel

Noctalia Shell on the Umbriel compositor, running next to the Plasma session, with the Noctalia greeter in place of `plasmalogin`. The configs live in opt-in local profiles, so the default deploy and the Plasma session stay untouched. Both `plasma.desktop` and `umbriel.desktop` are offered at login, so the session is chosen on the login screen.

Install:
```bash
sudo pacman -Syu noctalia umbriel greetd noctalia-greeter
```

Deploy the user configs:
```bash
dotter -l .dotter/umbriel.toml --cache-file .dotter/cache-umbriel.toml --cache-directory .dotter/cache-umbriel deploy --dry-run -v
```

```bash
dotter -l .dotter/umbriel.toml --cache-file .dotter/cache-umbriel.toml --cache-directory .dotter/cache-umbriel deploy -v
```

Deploy the greetd config and switch display managers. `--force` replaces the package's stock `agreety` config, so review the dry-run first. Keep a TTY open, and never stop the active display manager with `--now` while logged in:
```bash
sudo dotter -l .dotter/umbriel-system.toml --cache-file .dotter/cache-umbriel-system.toml --cache-directory .dotter/cache-umbriel-system deploy --dry-run -v
```

```bash
sudo dotter -l .dotter/umbriel-system.toml --cache-file .dotter/cache-umbriel-system.toml --cache-directory .dotter/cache-umbriel-system deploy --force -v
```

```bash
sudo systemd-tmpfiles --create noctalia-greeter.conf
```

```bash
sudo noctalia-greeter-apply-appearance --setup-system
```

```bash
sudo systemctl disable plasmalogin.service
```

```bash
sudo systemctl enable greetd.service
```

Reboot afterwards. To revert:
```bash
sudo systemctl disable greetd.service
```

```bash
sudo systemctl enable plasmalogin.service
```

`umbriel config validate` checks the Umbriel config without starting a compositor.

### Keyring

Noctalia stores encrypted state through the desktop Secret Service, and neither Noctalia nor Umbriel ships a provider. This setup keeps KWallet, which Plasma brings, so `/etc/pam.d/greetd` needs the `pam_kwallet5.so` lines from `/usr/lib/pam.d/plasmalogin` (`auth optional` and `session ... auto_start`) to keep wallet auto-unlock for the KDE session.

On a fresh Umbriel-only system prefer GNOME Keyring: Chromium picks the KWallet backend only when `XDG_CURRENT_DESKTOP` contains `KDE`, so under `umbriel` it uses libsecret. Install `gnome-keyring` and add `pam_gnome_keyring.so` (`auth optional`, plus `session ... auto_start`) to `/etc/pam.d/greetd`, and Chromium-based apps need no extra flag. With KWallet instead they need `--password-store=kwallet6`: this machine keeps overrides for Vivaldi and Chrome in `~/.local/share/applications`, deliberately outside these dotfiles.
