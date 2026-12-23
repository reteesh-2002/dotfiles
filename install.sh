#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d_%H%M%S)"

link_file() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        echo "[ok]      $dst"
        return
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        mv "$dst" "${dst}${BACKUP_SUFFIX}"
        echo "[backup]  $dst -> ${dst}${BACKUP_SUFFIX}"
    fi

    ln -s "$src" "$dst"
    echo "[linked]  $dst -> $src"
}

echo "Installing dotfiles from $DOTFILES_DIR..."

# Check dependencies and offer to install missing ones (Arch / CachyOS)
check_deps() {
    local -A cmd_pkg=(
        [hyprctl]="hyprland"
        [noctalia]="noctalia-shell"
        [noctalia-greeter]="noctalia-greeter"
        [kitty]="kitty"
        [fish]="fish"
        [luciole]="luciole"
        [fastfetch]="fastfetch"
        [btop]="btop"
        [cava]="cava"
        [qt6ct]="qt6ct"
        [cargo]="rust"
        [wl-copy]="wl-clipboard"
        [brightnessctl]="brightnessctl"
        [playerctl]="playerctl"
    )
    local missing=()
    for cmd in "${!cmd_pkg[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing+=("${cmd_pkg[$cmd]}")
        fi
    done

    if command -v pacman >/dev/null 2>&1; then
        for pkg in papirus-icon-theme ttf-jetbrains-mono-nerd; do
            pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
        done
    fi

    if (( ${#missing[@]} == 0 )); then
        echo "[ok]      All required packages are installed."
        return
    fi

    echo "Missing packages: ${missing[*]}"
    if [[ -t 0 ]]; then
        read -rp "Install missing packages now? (may prompt for sudo password) [y/N]: " reply
    else
        reply="n"
    fi

    if [[ "${reply,,}" == "y" || "${reply,,}" == "yes" ]]; then
        if command -v cachyos-rate-mirrors >/dev/null 2>&1; then
            sudo cachyos-rate-mirrors || true
        fi
        if command -v yay >/dev/null 2>&1; then
            yay -Syu --needed "${missing[@]}"
        elif command -v paru >/dev/null 2>&1; then
            paru -Syu --needed "${missing[@]}"
        elif command -v pacman >/dev/null 2>&1; then
            sudo pacman -Syu --needed "${missing[@]}"
        else
            echo "Please install these packages using your distro's package manager: ${missing[*]}"
        fi
    else
        echo "Skipping package installation; continuing with config symlinks..."
    fi
}

check_deps

# Adapt literal home paths when running under a different username
if [[ "$HOME" != "/home/redark" ]]; then
    sed -i "s|/home/redark|$HOME|g" "$DOTFILES_DIR/qt6ct/qt6ct.conf" "$DOTFILES_DIR/noctalia/settings.toml"
fi

# Hyprland & lock/idle
link_file "$DOTFILES_DIR/hypr/hyprland.conf" "$HOME/.config/hypr/hyprland.conf"
link_file "$DOTFILES_DIR/hypr/hyprland.lua"  "$HOME/.config/hypr/hyprland.lua"
link_file "$DOTFILES_DIR/hypr/hypridle.conf" "$HOME/.config/hypr/hypridle.conf"
link_file "$DOTFILES_DIR/hypr/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf"

# Noctalia shell & dynamic wallpaper theming
link_file "$DOTFILES_DIR/noctalia/settings.toml" "$HOME/.local/state/noctalia/settings.toml"

# Kitty, Fish, Fastfetch, btop & cava
link_file "$DOTFILES_DIR/kitty/kitty.conf"                       "$HOME/.config/kitty/kitty.conf"
link_file "$DOTFILES_DIR/fish/config.fish"                       "$HOME/.config/fish/config.fish"
link_file "$DOTFILES_DIR/fish/functions/fish_prompt.fish"        "$HOME/.config/fish/functions/fish_prompt.fish"
link_file "$DOTFILES_DIR/fish/functions/fish_right_prompt.fish"  "$HOME/.config/fish/functions/fish_right_prompt.fish"
link_file "$DOTFILES_DIR/fastfetch/config.jsonc"                 "$HOME/.config/fastfetch/config.jsonc"
link_file "$DOTFILES_DIR/btop/btop.conf"                         "$HOME/.config/btop/btop.conf"
link_file "$DOTFILES_DIR/cava/config"                            "$HOME/.config/cava/config"

# Scripts & Wallpapers
mkdir -p "$HOME/.local/bin" "$HOME/Pictures"
link_file "$DOTFILES_DIR/scripts/wallpaper-menu" "$HOME/.local/bin/wallpaper-menu"
link_file "$DOTFILES_DIR/wallpapers"             "$HOME/Pictures/Wallpaper"

# GTK 3 / GTK 4, Qt6 & Thunar
link_file "$DOTFILES_DIR/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
link_file "$DOTFILES_DIR/gtk-3.0/gtk.css"      "$HOME/.config/gtk-3.0/gtk.css"
link_file "$DOTFILES_DIR/gtk-4.0/gtk.css"      "$HOME/.config/gtk-4.0/gtk.css"
link_file "$DOTFILES_DIR/qt6ct/qt6ct.conf"                             "$HOME/.config/qt6ct/qt6ct.conf"
link_file "$DOTFILES_DIR/vscode/settings.json"                         "$HOME/.config/Code/User/settings.json"
link_file "$DOTFILES_DIR/xdg-desktop-portal/hyprland-portals.conf"     "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf"

# Build & enable lightweight Rust theme-sync background service
if command -v cargo >/dev/null 2>&1; then
    (cd "$DOTFILES_DIR/theme-sync" && cargo build --release)
    install -m 755 "$DOTFILES_DIR/theme-sync/target/release/theme-sync" "$HOME/.local/bin/theme-sync"
    "$HOME/.local/bin/theme-sync" --once || true
fi

link_file "$DOTFILES_DIR/systemd/user/theme-sync.service" "$HOME/.config/systemd/user/theme-sync.service"
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload || true
    systemctl --user enable --now theme-sync.service || true
    systemctl --user restart theme-sync.service || true
fi

# Apply GTK/icon/cursor defaults if gsettings is available
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    gsettings set org.gnome.desktop.interface icon-theme 'Nordzy-dark' || true
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice' || true
fi

# Prefer Luciole as default file manager if installed
if command -v luciole >/dev/null 2>&1 && command -v xdg-mime >/dev/null 2>&1; then
    xdg-mime default dev.noctalia.luciole.desktop inode/directory || true
fi

# Configure greetd + noctalia-greeter + keyring PAM unlock if not yet configured
setup_greeter() {
    command -v noctalia-greeter >/dev/null 2>&1 || return 0
    if grep -q "noctalia-greeter-session" /etc/greetd/config.toml 2>/dev/null \
       && grep -q "pam_gnome_keyring.so" /etc/pam.d/greetd 2>/dev/null; then
        echo "[ok]      noctalia-greeter & keyring PAM already configured."
        return 0
    fi

    [[ -t 0 ]] || return 0
    read -rp "Configure greetd + noctalia-greeter (replaces SDDM)? [y/N]: " reply
    [[ "${reply,,}" == "y" || "${reply,,}" == "yes" ]] || return 0

    printf '[terminal]\nvt = 1\n\n[default_session]\ncommand = "/usr/bin/noctalia-greeter-session -- --session Hyprland"\nuser = "greeter"\n' \
        | sudo tee /etc/greetd/config.toml >/dev/null

    if [[ -x /usr/share/noctalia-greeter/setup_greetd_pam.sh ]]; then
        sudo /usr/share/noctalia-greeter/setup_greetd_pam.sh || true
    fi

    if ! grep -q "pam_gnome_keyring.so" /etc/pam.d/greetd 2>/dev/null; then
        printf '\n-auth       optional     pam_gnome_keyring.so\n-session    optional     pam_gnome_keyring.so auto_start\n' \
            | sudo tee -a /etc/pam.d/greetd >/dev/null
    fi

    sudo noctalia-greeter passwordless-sync enable "$USER" || true
    systemctl is-enabled sddm >/dev/null 2>&1 && sudo systemctl disable sddm || true
    sudo systemctl enable greetd
}

setup_greeter

# Reload Noctalia & apply wallpaper templates if running
if command -v noctalia >/dev/null 2>&1 && pgrep -x noctalia >/dev/null 2>&1; then
    noctalia msg config-reload || true
    noctalia msg templates-apply || true
    noctalia msg greeter-sync || true
fi

echo "Done!"
