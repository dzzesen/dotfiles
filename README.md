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
