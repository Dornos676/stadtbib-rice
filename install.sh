#!/usr/bin/env bash
# ╔═══════════════════════════════════════════════════════╗
# ║              Stadtbib Rice Installer                  ║
# ║    Arch Linux · Hyprland · Cyan Library Theme         ║
# ║  Run after a fresh base Arch install (with a user).   ║
# ╚═══════════════════════════════════════════════════════╝

set -euo pipefail

RICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BG_PATH="$HOME/.local/share/backgrounds/stadtbib.jpg"

# ── Terminal colors ────────────────────────────────────────────────────────────
C='\033[0;36m'   # cyan
W='\033[1;37m'   # white
G='\033[0;32m'   # green
R='\033[0;31m'   # red
Y='\033[1;33m'   # yellow
D='\033[2;37m'   # dim
N='\033[0m'      # reset

step()  { echo -e "\n${C}▸${W} $*${N}"; }
ok()    { echo -e "  ${G}✓${N} $*"; }
warn()  { echo -e "  ${Y}⚠${N} $*"; }
err()   { echo -e "  ${R}✗${N} $*"; }
info()  { echo -e "  ${D}· $*${N}"; }

banner() {
cat << 'EOF'

   ███████╗████████╗ █████╗ ██████╗ ████████╗██████╗ ██╗██████╗
   ██╔════╝╚══██╔══╝██╔══██╗██╔══██╗╚══██╔══╝██╔══██╗██║██╔══██╗
   ███████╗   ██║   ███████║██║  ██║   ██║   ██████╔╝██║██████╔╝
   ╚════██║   ██║   ██╔══██║██║  ██║   ██║   ██╔══██╗██║██╔══██╗
   ███████║   ██║   ██║  ██║██████╔╝   ██║   ██████╔╝██║██████╔╝
   ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═════╝    ╚═╝   ╚═════╝ ╚═╝╚═════╝

EOF
echo -e "   ${C}Arch Linux Rice · Stuttgart City Library theme${N}"
echo -e "   ${D}Hyprland · Waybar · Kitty · Walker · rmpc · LazyVim${N}"
echo
}

# ── Preflight ──────────────────────────────────────────────────────────────────
check_requirements() {
    step "Checking requirements"

    if ! command -v pacman &>/dev/null; then
        err "This script requires Arch Linux (pacman not found)."
        exit 1
    fi

    if [ "$EUID" -eq 0 ]; then
        err "Run as your regular user, not root. (sudo access required)"
        exit 1
    fi

    if ! sudo -n true 2>/dev/null; then
        info "You may be prompted for your sudo password."
    fi

    ok "Running as $(whoami) on Arch Linux"
}

# ── yay ───────────────────────────────────────────────────────────────────────
install_yay() {
    step "AUR helper (yay)"
    if command -v yay &>/dev/null; then
        ok "yay already installed ($(yay --version | head -1))"
        return
    fi
    sudo pacman -S --needed --noconfirm git base-devel
    local tmp
    tmp="$(mktemp -d)"
    git clone --depth 1 https://aur.archlinux.org/yay.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si --noconfirm)
    rm -rf "$tmp"
    ok "yay installed"
}

# ── Packages ───────────────────────────────────────────────────────────────────
install_packages() {
    step "Installing packages (official repos)"

    PACMAN_PKGS=(
        # Hyprland stack
        hyprland hyprlock hypridle
        xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
        qt5-wayland qt6-wayland wayland-protocols
        # Display manager
        sddm
        # Wallpaper
        swww
        # Bar
        waybar
        # Terminal
        kitty
        # File manager
        nautilus gvfs gvfs-mtp
        # Editor
        neovim git lazygit ripgrep fd nodejs npm unzip curl wget
        # Fonts
        ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols
        noto-fonts noto-fonts-emoji noto-fonts-cjk
        # Audio (filled in by choose_audio)
        pavucontrol
        # Music
        mpd mpc
        # Network
        networkmanager network-manager-applet
        # Screenshot
        grim slurp
        # Clipboard
        wl-clipboard cliphist
        # Notifications
        dunst libnotify
        # Backlight
        brightnessctl
        # Media control
        playerctl
        # Auth
        polkit-gnome
        # GTK
        gnome-themes-extra
        # Utilities
        bash-completion btop fastfetch fzf jq zip unrar p7zip
        # Image viewer
        imv
        # PDF
        zathura zathura-pdf-mupdf
        # Misc
        xdg-utils xdg-user-dirs
    )

    sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}" \
        && ok "Official packages installed" \
        || { err "Some packages failed — check output above"; }

    step "Installing AUR packages"

    AUR_PKGS=(
        walker-bin
        rmpc
        hyprpicker
        nwg-look
        papirus-icon-theme
        obsidian
        adw-gtk3
        ttf-inter
    )

    yay -S --needed --noconfirm "${AUR_PKGS[@]}" \
        && ok "AUR packages installed" \
        || { warn "Some AUR packages failed — continuing anyway"; }

    # Install chosen audio stack
    step "Installing audio stack (${AUDIO_CHOICE})"
    if [[ "$AUDIO_CHOICE" == "pipewire" ]]; then
        sudo pacman -S --needed --noconfirm pipewire pipewire-pulse wireplumber
        systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true
        ok "PipeWire installed"
    else
        sudo pacman -S --needed --noconfirm pulseaudio pulseaudio-alsa pulseaudio-bluetooth
        systemctl --user enable --now pulseaudio 2>/dev/null || true
        ok "PulseAudio installed"
    fi
}

# ── NVIDIA driver ──────────────────────────────────────────────────────────────
setup_nvidia() {
    step "NVIDIA GPU detected — installing drivers"

    sudo pacman -S --needed --noconfirm \
        nvidia-dkms nvidia-utils nvidia-settings \
        libva-nvidia-driver egl-wayland

    # DRM kernel mode setting (required for Hyprland)
    sudo mkdir -p /etc/modprobe.d
    printf 'options nvidia-drm modeset=1\noptions nvidia NVreg_PreserveVideoMemoryAllocations=1\n' \
        | sudo tee /etc/modprobe.d/nvidia.conf > /dev/null

    # Load nvidia modules early in initramfs
    sudo sed -i 's/^MODULES=(\(.*\))/MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm \1)/' \
        /etc/mkinitcpio.conf
    sudo mkinitcpio -P linux

    # Suspend/resume support
    sudo systemctl enable nvidia-suspend nvidia-hibernate nvidia-resume 2>/dev/null || true

    ok "NVIDIA drivers installed — reboot after this script finishes"
}

detect_and_setup_gpu() {
    step "Detecting GPU"
    sudo pacman -S --needed --noconfirm pciutils &>/dev/null
    if lspci | grep -qi nvidia; then
        info "NVIDIA GPU found"
        setup_nvidia
    else
        ok "Non-NVIDIA GPU — no extra driver setup needed"
    fi
}

# ── Config files ───────────────────────────────────────────────────────────────
deploy_configs() {
    step "Deploying configuration files"

    local timestamp
    timestamp="$(date +%Y%m%d_%H%M%S)"

    backup_dir() {
        local d="$CONFIG_DIR/$1"
        if [ -d "$d" ]; then
            mv "$d" "${d}.bak_${timestamp}"
            info "Backed up $d"
        fi
    }

    backup_dir hypr
    backup_dir waybar
    backup_dir kitty
    backup_dir walker
    backup_dir rmpc
    backup_dir dunst
    backup_dir gtk-3.0
    backup_dir gtk-4.0

    cp -r "$RICE_DIR/config/hypr"     "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/waybar"   "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/kitty"    "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/walker"   "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/rmpc"     "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/dunst"    "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/gtk-3.0"  "$CONFIG_DIR/"
    cp -r "$RICE_DIR/config/gtk-4.0"  "$CONFIG_DIR/"

    chmod +x "$CONFIG_DIR/waybar/scripts/power-menu.sh"

    ok "Config files deployed"
}

# ── LazyVim ────────────────────────────────────────────────────────────────────
setup_lazyvim() {
    step "Setting up LazyVim"

    if [ -d "$CONFIG_DIR/nvim" ]; then
        mv "$CONFIG_DIR/nvim" "$CONFIG_DIR/nvim.bak_$(date +%Y%m%d_%H%M%S)"
        info "Backed up existing nvim config"
    fi

    info "Cloning LazyVim starter..."
    git clone --depth 1 https://github.com/LazyVim/starter "$CONFIG_DIR/nvim"
    rm -rf "$CONFIG_DIR/nvim/.git"

    mkdir -p "$CONFIG_DIR/nvim/lua/plugins"
    cp "$RICE_DIR/config/nvim/lua/plugins/stadtbib.lua" \
       "$CONFIG_DIR/nvim/lua/plugins/"

    ok "LazyVim installed — plugins will download on first launch"
}

# ── Wallpaper ──────────────────────────────────────────────────────────────────
setup_wallpaper() {
    step "Setting up wallpaper"
    mkdir -p "$(dirname "$BG_PATH")"
    mkdir -p "$HOME/Pictures"

    if [ -f "$RICE_DIR/assets/wallpaper.jpg" ]; then
        cp "$RICE_DIR/assets/wallpaper.jpg" "$BG_PATH"
        ok "Wallpaper installed"
    else
        warn "No wallpaper found at assets/wallpaper.jpg"
        warn "Place the Stuttgart City Library image at: $BG_PATH"
        warn "Then run: swww img $BG_PATH"
        # Create a placeholder so swww doesn't crash on first launch
        touch "$BG_PATH" 2>/dev/null || true
    fi
}

# ── MPD ────────────────────────────────────────────────────────────────────────
setup_mpd() {
    step "Setting up MPD"

    mkdir -p "$HOME/Music"
    mkdir -p "$HOME/.local/share/mpd/playlists"
    mkdir -p "$CONFIG_DIR/mpd"

    cp "$RICE_DIR/config/mpd/mpd.conf" "$CONFIG_DIR/mpd/"

    systemctl --user enable --now mpd 2>/dev/null || true
    ok "MPD enabled (add music files to ~/Music/)"
}

# ── Services ───────────────────────────────────────────────────────────────────
enable_services() {
    step "Enabling system services"

    sudo systemctl enable --now NetworkManager
    sudo systemctl enable sddm

    ok "NetworkManager, SDDM enabled"
}

# ── XDG dirs ──────────────────────────────────────────────────────────────────
setup_xdg() {
    step "Creating XDG user directories"
    xdg-user-dirs-update
    ok "XDG directories created"
}

# ── GTK theme ─────────────────────────────────────────────────────────────────
setup_gtk() {
    step "Applying GTK theme (adw-gtk3-dark)"
    gsettings set org.gnome.desktop.interface gtk-theme      'adw-gtk3-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme     'Papirus-Dark'  2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme   'Adwaita'       2>/dev/null || true
    gsettings set org.gnome.desktop.interface font-name      'Inter 10'      2>/dev/null || true
    gsettings set org.gnome.desktop.interface color-scheme   'prefer-dark'   2>/dev/null || true
    ok "GTK theme applied"
}

# ── Shell setup ────────────────────────────────────────────────────────────────
setup_shell() {
    step "Configuring shell"

    local PROFILE="$HOME/.bash_profile"
    local MARKER="# stadtbib-rice"

    if ! grep -q "$MARKER" "$PROFILE" 2>/dev/null; then
        cat >> "$PROFILE" << 'PROFILE_EOF'

# stadtbib-rice — auto-start Hyprland on TTY1
if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" = "1" ]; then
    exec Hyprland
fi
PROFILE_EOF
        ok "Added Hyprland auto-start to ~/.bash_profile"
    else
        ok "Hyprland auto-start already in ~/.bash_profile"
    fi

    # Useful aliases
    local BASHRC="$HOME/.bashrc"
    if ! grep -q "$MARKER" "$BASHRC" 2>/dev/null; then
        cat >> "$BASHRC" << 'BASHRC_EOF'

# stadtbib-rice aliases
alias ls='ls --color=auto'
alias ll='ls -alh --color=auto'
alias la='ls -A --color=auto'
alias grep='grep --color=auto'
alias v='nvim'
alias vim='nvim'
alias music='rmpc'
alias files='nautilus &'
alias fetch='fastfetch'
alias clip='cliphist list | walker --dmenu | cliphist decode | wl-copy'
BASHRC_EOF
        ok "Shell aliases added to ~/.bashrc"
    fi
}

# ── Shortcuts reference ────────────────────────────────────────────────────────
install_shortcuts() {
    cp "$RICE_DIR/SHORTCUTS.md" "$HOME/SHORTCUTS.md"
    ok "Shortcut reference saved to ~/SHORTCUTS.md"
}

# ── Summary ────────────────────────────────────────────────────────────────────
print_summary() {
    echo
    echo -e "${C}╔═══════════════════════════════════════════════════╗${N}"
    echo -e "${C}║${W}         Installation Complete!                    ${C}║${N}"
    echo -e "${C}╠═══════════════════════════════════════════════════╣${N}"
    echo -e "${C}║${N}                                                   ${C}║${N}"
    echo -e "${C}║${N}  ${G}1.${N} Place your wallpaper at:                     ${C}║${N}"
    echo -e "${C}║${N}     ${D}~/.local/share/backgrounds/stadtbib.jpg${N}      ${C}║${N}"
    echo -e "${C}║${N}                                                   ${C}║${N}"
    echo -e "${C}║${N}  ${G}2.${N} Log out, select ${W}Hyprland${N} in SDDM           ${C}║${N}"
    echo -e "${C}║${N}                                                   ${C}║${N}"
    echo -e "${C}║${N}  ${G}3.${N} Add music files to ${W}~/Music/${N}               ${C}║${N}"
    echo -e "${C}║${N}     then run ${W}mpc update${N} in terminal              ${C}║${N}"
    echo -e "${C}║${N}                                                   ${C}║${N}"
    echo -e "${C}║${N}  ${G}4.${N} Shortcut reference: ${W}~/SHORTCUTS.md${N}         ${C}║${N}"
    echo -e "${C}║${N}                                                   ${C}║${N}"
    echo -e "${C}║${N}  ${W}Super + Enter${N}  → terminal                        ${C}║${N}"
    echo -e "${C}║${N}  ${W}Super + Space${N}  → launcher                        ${C}║${N}"
    echo -e "${C}║${N}  ${W}Super + Q${N}      → close window                    ${C}║${N}"
    echo -e "${C}║${N}  ${W}Super + Escape${N} → lock screen                     ${C}║${N}"
    echo -e "${C}║${N}                                                   ${C}║${N}"
    echo -e "${C}╚═══════════════════════════════════════════════════╝${N}"
    echo
}

# ── Audio selection ────────────────────────────────────────────────────────────
choose_audio() {
    echo
    echo -e "${C}▸${W} Audio server${N}"
    echo -e "  ${C}1${N}) PipeWire  ${D}(recommended — modern, low-latency, PulseAudio-compatible)${N}"
    echo -e "  ${C}2${N}) PulseAudio ${D}(legacy, widely supported)${N}"
    echo
    while true; do
        read -rp "  Pick [1/2] (default: 1): " audio_pick
        audio_pick="${audio_pick:-1}"
        case "$audio_pick" in
            1) AUDIO_CHOICE="pipewire";  info "Using PipeWire"; break ;;
            2) AUDIO_CHOICE="pulseaudio"; info "Using PulseAudio"; break ;;
            *) echo "  Please enter 1 or 2" ;;
        esac
    done
}

# ── Main ───────────────────────────────────────────────────────────────────────
main() {
    clear
    banner

    echo -e "${W}This installer will:${N}"
    echo -e "  • Install Hyprland, Waybar, Kitty, Walker, Obsidian"
    echo -e "  • Install MPD + rmpc, LazyVim, Nautilus, dunst"
    echo -e "  • Deploy all Stadtbib theme configs"
    echo -e "  • Enable SDDM, NetworkManager, audio stack, MPD"
    echo -e "  • Auto-detect NVIDIA GPU and install drivers if needed"
    echo
    echo -e "${Y}Existing configs in ~/.config/ will be backed up.${N}"
    echo
    read -rp "Continue? [y/N] " answer
    [[ "${answer,,}" != "y" ]] && { echo "Aborted."; exit 0; }

    choose_audio

    check_requirements
    install_yay
    install_packages
    detect_and_setup_gpu
    deploy_configs
    setup_lazyvim
    setup_wallpaper
    setup_mpd
    enable_services
    setup_xdg
    setup_gtk
    setup_shell
    install_shortcuts

    print_summary
}

main "$@"
