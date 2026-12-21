
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# FedoraDux - Fedora Minimal Setup
# Hyprland + Kitty + DUX Shell + Zsh + Neovim
# ==========================================

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Colors
GREEN='\033[1;32m'
RED='\033[1;31m'
RESET='\033[0m'

log() {
    echo -e "\n${GREEN}[ FedoraDux ]${RESET} $*"
}

error() {
    echo -e "\n${RED}[ ERROR ]${RESET} $*" >&2
    exit 1
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Error handler
trap 'error "Installation failed at line $LINENO. Check the output above."' ERR

# Check root
if [[ "$EUID" -eq 0 ]]; then
    error "Do not run this script as root. Run it as your normal user."
fi

# Check Fedora
if [[ ! -f /etc/fedora-release ]]; then
    error "This installer is designed for Fedora Linux."
fi

log "Starting FedoraDux installation..."

# ==========================================
# 1. System update
# ==========================================

log "Updating Fedora..."

sudo -v
sudo dnf upgrade --refresh -y

# ==========================================
# 2. Install basic dependencies
# ==========================================

log "Installing basic dependencies..."

sudo dnf install -y \
    git \
    curl \
    wget \
    unzip \
    tar \
    fontconfig \
    stow \
    dnf-plugins-core

# ==========================================
# 3. Enable COPR repositories
# ==========================================

log "Enabling COPR repositories..."

sudo dnf copr enable -y sneexy/zen-browser
sudo dnf copr enable -y lihaohong/yazi

# ==========================================
# 4. Install DUX Modular Shell
# ==========================================

if ! command_exists dms; then
    log "Installing DUX Modular Shell..."

    sudo -v

    curl -fsSL https://install.duxlabs.dev | \
        sh -s -- -c hyprland -t kitty -y
else
    log "DUX Modular Shell is already installed. Skipping."
fi

# ==========================================
# 5. Install applications
# ==========================================

log "Installing FedoraDux applications..."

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
    fontconfig
)

sudo dnf install -y "${PACKAGES[@]}"

# ==========================================
# 6. Install JetBrainsMono Nerd Font
# ==========================================

log "Installing JetBrainsMono Nerd Font..."

FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"

mkdir -p "$FONT_DIR"

if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then

    FONT_ARCHIVE="$(mktemp --suffix=.zip)"

    curl -fL \
        https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip \
        -o "$FONT_ARCHIVE"

    unzip -o "$FONT_ARCHIVE" -d "$FONT_DIR"

    rm -f "$FONT_ARCHIVE"

    fc-cache -f
else
    log "JetBrainsMono Nerd Font is already installed."
fi

# ==========================================
# 7. Install dotfiles using GNU Stow
# ==========================================

log "Installing FedoraDux dotfiles..."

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

        stow \
            --dir="$DOTFILES" \
            --target="$HOME" \
            --restow \
            "$package"

    else
        log "Skipping $package (configuration not found)."
    fi

done

# ==========================================
# 8. Configure DMS systemd integration
# ==========================================

if command_exists dms; then

    log "Enabling DMS systemd integration..."

    dms systemd enable

else
    error "DMS installation was not successful."
fi

# ==========================================
# 9. Set Zsh as default shell
# ==========================================

log "Configuring Zsh..."

ZSH_PATH="$(command -v zsh)"
CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"

if ! grep -Fxq "$ZSH_PATH" /etc/shells; then
    error "$ZSH_PATH is not listed in /etc/shells."
fi

if [[ "$CURRENT_SHELL" != "$ZSH_PATH" ]]; then
    chsh -s "$ZSH_PATH"
else
    log "Zsh is already your default shell."
fi

# ==========================================
# 10. Installation complete
# ==========================================

log "FedoraDux installation completed successfully!"

echo
echo "Installed environment:"
echo "  - Hyprland"
echo "  - Kitty"
echo "  - DUX Modular Shell"
echo "  - Zen Browser"
echo "  - Zsh"
echo "  - Neovim"
echo "  - Yazi"
echo "  - JetBrainsMono Nerd Font"
echo
echo "Next step:"
echo "  sudo reboot"
echo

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
