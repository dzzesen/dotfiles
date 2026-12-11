#!/bin/sh
set -eu

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

require_manager() {
    command -v "$1" >/dev/null 2>&1 || fail "Missing $1; see README.md for recovery prerequisites."
}

run_install() {
    manager=$1
    package=$2
    shift 2
    printf '%s: %s\n' "$manager" "$package"
    "$manager" "$@" "$package" || exit "$?"
}

install_paru() {
    require_manager paru
    run_install paru "$1" -S --needed
}

install_pnpm() {
    if [ "${pnpm_ready:-no}" != yes ]; then
        require_manager pnpm
        pnpm_bin=$(pnpm bin -g) || fail "Could not resolve pnpm's global bin directory; deploy the home profile first."
        [ -d "$pnpm_bin" ] || fail "Create the pnpm global bin directory before running this installer: $pnpm_bin"
        case ":$PATH:" in
            *":$pnpm_bin:"*) ;;
            *) fail "Add the pnpm global bin directory to PATH before running this installer: $pnpm_bin" ;;
        esac
        pnpm_ready=yes
    fi
    run_install pnpm "$1" add --global
}

install_cargo() {
    if [ "${cargo_ready:-no}" != yes ]; then
        require_manager cargo
        RUSTUP_AUTO_INSTALL=0 cargo --version >/dev/null || fail "No working Cargo toolchain; set up stable Rust before running this installer."
        cargo_ready=yes
    fi
    run_install cargo "$1" install --locked
}

install_paru accountsservice
install_paru alsa-firmware
install_paru alsa-plugins
install_paru alsa-utils
install_paru ansible
install_paru ansible-lint
install_paru ark
install_paru asio
install_paru awesome-terminal-fonts
install_paru bash-completion
install_paru bind
install_paru bluedevil
install_paru bluez
install_paru bluez-hid2hci
install_paru bluez-libs
install_paru bluez-obex
install_paru bluez-utils
install_paru boost
install_paru breeze-gtk
install_paru btop
install_paru cachy-update
install_paru cachyos-emerald-kde-theme-git
install_paru cachyos-fish-config
install_paru cachyos-hello
install_paru cachyos-hooks
install_paru cachyos-iridescent-kde
install_paru cachyos-kde-settings
install_paru cachyos-kernel-manager
install_paru cachyos-nord-kde-theme-git
install_paru cachyos-packageinstaller
install_paru cachyos-rate-mirrors
install_paru cachyos-settings
install_paru cachyos-wallpapers
install_paru cachyos-zsh-config
install_paru cantarell-fonts
install_paru char-white
install_paru chwd
install_paru claude-desktop
install_paru cloudflared
install_paru cmake
install_paru cpupower
install_paru deno
install_paru dmidecode
install_paru dmraid
install_paru dnsmasq
install_paru dosfstools
install_paru dotter-rs
install_paru duf
install_paru dux-files-bin
install_paru dux-greeter-bin
install_paru dux-shell
install_paru efitools
install_paru egl-wayland
install_paru enet
install_paru engram-bin
install_paru ethtool
install_paru exfatprogs
install_paru f2fs-tools
install_paru fastfetch
install_paru ffmpegthumbnailer
install_paru ffmpegthumbs
install_paru filelight
install_paru firefox

install_paru foot
install_paru fsarchiver
install_paru fwupd
install_paru git
install_paru git-lfs
install_paru github-cli
install_paru glances
install_paru gloox
install_paru google-chrome
install_paru gpu-screen-recorder
install_paru greetd
install_paru grim
install_paru gst-libav
install_paru gst-plugin-pipewire
install_paru gst-plugin-va
install_paru gst-plugins-bad
install_paru gst-plugins-ugly
install_paru hdparm
install_paru hwdetect
install_paru hwinfo
install_paru inetutils
install_paru iwd
install_paru jfsutils
install_paru joshuto
install_paru just
install_paru kcalc
install_paru kde-gtk-config
install_paru kdeconnect
install_paru kdegraphics-thumbnailers
install_paru kdeplasma-addons
install_paru kdialog
install_paru kinfocenter
install_paru kio-admin
install_paru kscreen
install_paru kwallet-pam
install_paru kwalletmanager
install_paru lazygit
install_paru less
install_paru libayatana-appindicator
install_paru libdvdcss
install_paru libgsf
install_paru libopenraw
install_paru libreoffice-fresh
install_paru lldb
install_paru logrotate
install_paru loupe
install_paru lsb-release
install_paru lsd
install_paru lsscsi
install_paru lvm2
install_paru man-db
install_paru man-pages
install_paru mdadm
install_paru meld
install_paru mesa-utils
install_paru miniupnpc
install_paru minizip-ng
install_paru mise
install_paru mkinitcpio
install_paru modemmanager
install_paru mpv
install_paru mtools
install_paru neovim
install_paru netctl
install_paru networkmanager
install_paru networkmanager-openvpn
install_paru nfs-utils
install_paru nilfs-utils
install_paru ninja
install_paru niri
install_paru nodejs
install_paru noto-fonts
install_paru noto-fonts-cjk
install_paru noto-fonts-emoji
install_paru nss-mdns

install_paru ollama
install_paru openssh
install_paru os-prober
install_paru otf-myna
install_paru pacman-contrib
install_paru papirus-icon-theme
install_paru partitionmanager
install_paru paru
install_paru pavucontrol
install_paru phonon-qt6-vlc
install_paru pipewire-alsa
install_paru pipewire-pulse
install_paru pkgfile
install_paru plasma-browser-integration
install_paru plasma-desktop
install_paru plasma-firewall
install_paru plasma-login-manager
install_paru plasma-nm
install_paru plasma-pa
install_paru plasma-systemmonitor
install_paru plasma-thunderbolt
install_paru plocate
install_paru pnpm
install_paru podman
install_paru podman-compose
install_paru poppler-glib
install_paru postgresql
install_paru power-profiles-daemon
install_paru powerdevil
install_paru proton-vpn-gtk-app
install_paru pv
install_paru python
install_paru python-defusedxml
install_paru python-packaging
install_paru rebuild-detector
install_paru reflector
install_paru ripgrep
install_paru rsync
install_paru rustup
install_paru s-nail
install_paru sg3_utils
install_paru shellcheck
install_paru shelly
install_paru signal-desktop
install_paru slack-desktop
install_paru slurp
install_paru smartmontools
install_paru sof-firmware
install_paru starship
install_paru subversion
install_paru switcheroo-control
install_paru sysfsutils
install_paru tabularis-bin
install_paru telegram-desktop
install_paru ttf-bitstream-vera
install_paru ttf-dejavu
install_paru ttf-hack-nerd
install_paru ttf-liberation
install_paru ttf-meslo-nerd
install_paru ttf-opensans
install_paru ufw
install_paru ufw-extras
install_paru unrar
install_paru unzip
install_paru upower
install_paru usb_modeswitch
install_paru usbutils
install_paru uv
install_paru vim
install_paru vivaldi
install_paru vlc-plugins-all
install_paru vulkan-icd-loader
install_paru wget
install_paru wf-recorder
install_paru wireplumber
install_paru wl-clipboard
install_paru wpa_supplicant
install_paru wxwidgets-gtk3
install_paru xdg-desktop-portal-gnome

install_paru xdg-user-dirs
install_paru xfsprogs
install_paru xl2tpd
install_paru xremap-niri-bin
install_paru xsettingsd
install_paru xwayland-satellite
install_paru zed
install_paru zip

install_pnpm @fission-ai/openspec

install_cargo cargo-expand
install_cargo cbindgen
install_cargo dioxus-cli
install_cargo trunk
