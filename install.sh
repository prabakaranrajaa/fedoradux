
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# FedoraDux - Fedora Minimal Setup
# Hyprland + Kitty + DMS + Zsh + Neovim
# ==========================================

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() {
    echo -e "\n\033[1;32m[ FedoraDux ]\033[0m $1"
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# 1. System update
log "Updating Fedora..."
sudo dnf upgrade --refresh -y

# 2. Install COPR support
log "Installing COPR support..."
sudo dnf install -y dnf-plugins-core

# 3. Enable repositories
log "Enabling COPR repositories..."
sudo dnf copr enable -y sneexy/zen-browser
sudo dnf copr enable -y lihaohong/yazi

# 4. Install packages
log "Installing applications..."

PACKAGES=(
    hyprland
    kitty
    zen-browser
    yazi
    neovim
    zsh
    stow
    git
    curl
    wget
    unzip
    tar
    mpv
    eza
    zoxide
    ripgrep
    htop
    btop
    cmatrix
    fastfetch
)

sudo dnf install -y "${PACKAGES[@]}"

# 5. Install JetBrainsMono Nerd Font
log "Installing JetBrainsMono Nerd Font..."

FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"
mkdir -p "$FONT_DIR"

curl -fL \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip \
    -o /tmp/JetBrainsMono.zip

unzip -o /tmp/JetBrainsMono.zip -d "$FONT_DIR"
fc-cache -f

# 6. Install dotfiles using GNU Stow
log "Installing dotfiles..."

STOW_PACKAGES=(
    fastfetch
    kitty
    nvim
    zsh
    yazi
    hyprland
)

for package in "${STOW_PACKAGES[@]}"; do
    if [[ -d "$DOTFILES/$package" ]]; then
        log "Stowing $package..."
        stow --dir="$DOTFILES" --target="$HOME" --restow "$package"
    else
        log "Skipping $package (directory not found)"
    fi
done

# 7. Configure DMS
if command_exists dms; then
    log "Configuring DMS and Hyprland..."
    dms setup
    dms systemd enable
else
    log "DMS not found. Skipping DMS configuration."
fi

# 8. Set Zsh as default shell
log "Setting Zsh as default shell..."

ZSH_PATH="$(command -v zsh)"

if [[ "$SHELL" != "$ZSH_PATH" ]]; then
    chsh -s "$ZSH_PATH"
fi

# 9. Complete
log "FedoraDux installation completed!"

echo
echo "Please reboot your system:"
echo "sudo reboot"
