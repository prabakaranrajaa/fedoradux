
#!/usr/bin/env bash

# =============================================================================
# FedoraDux - Interactive Fedora Setup
# Fedora Minimal | Hyprland | DUX Modular Shell
# =============================================================================

set -Eeuo pipefail
IFS=$'\n\t'

readonly VERSION="2.0.0"
readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly STATE_DIR="${HOME}/.local/state/fedoradux"
readonly LOG_FILE="${STATE_DIR}/install.log"

readonly FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

readonly ZEN_COPR="sneexy/zen-browser"
readonly YAZI_COPR="lihaohong/yazi"

PKG_MANAGER=""
COPR_PLUGIN=""

# =============================================================================
# Colors
# =============================================================================

if [[ -t 1 ]]; then
    GREEN='\033[1;32m'
    BLUE='\033[1;34m'
    CYAN='\033[1;36m'
    YELLOW='\033[1;33m'
    RED='\033[1;31m'
    RESET='\033[0m'
else
    GREEN='' BLUE='' CYAN='' YELLOW='' RED='' RESET=''
fi

# =============================================================================
# Logging
# =============================================================================

mkdir -p "$STATE_DIR"
touch "$LOG_FILE"

exec > >(tee -a "$LOG_FILE") 2>&1

log() {
    printf "\n${GREEN}[ FedoraDux ]${RESET} %s\n" "$*"
}

info() {
    printf "${BLUE}[ INFO ]${RESET} %s\n" "$*"
}

warn() {
    printf "${YELLOW}[ WARNING ]${RESET} %s\n" "$*" >&2
}

die() {
    printf "${RED}[ ERROR ]${RESET} %s\n" "$*" >&2
    return 1
}

pause() {
    echo
    read -rp "Press Enter to continue..." _
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# =============================================================================
# Error handling
# =============================================================================

on_error() {
    local status=$?
    local line=${BASH_LINENO[0]:-unknown}

    printf "\n${RED}[ ERROR ] Installation failed.${RESET}\n"
    printf "Line: %s\nExit code: %s\n" "$line" "$status"
    printf "Log: %s\n" "$LOG_FILE"

    return "$status"
}

trap 'on_error' ERR

# =============================================================================
# System validation
# =============================================================================

check_system() {
    log "Checking Fedora system..."

    [[ $EUID -ne 0 ]] || {
        echo "Do not run this script as root."
        return 1
    }

    [[ -f /etc/fedora-release ]] || {
        echo "Fedora Linux is required."
        return 1
    }

    for cmd in sudo rpm curl git; do
        command_exists "$cmd" || {
            echo "Missing required command: $cmd"
            return 1
        }
    done

    sudo -v

    if command_exists dnf5; then
        PKG_MANAGER="dnf5"
        COPR_PLUGIN="dnf5-plugins"
    else
        PKG_MANAGER="dnf"
        COPR_PLUGIN="dnf-plugins-core"
    fi

    info "User: $(id -un)"
    info "Fedora: $(rpm -E '%fedora')"
    info "Architecture: $(uname -m)"
    info "Package manager: $PKG_MANAGER"
}

# =============================================================================
# Package helpers
# =============================================================================

pkg_install() {
    sudo "$PKG_MANAGER" install -y "$@"
}

# =============================================================================
# 1. Update Fedora
# =============================================================================

update_system() {
    log "Updating Fedora..."

    sudo "$PKG_MANAGER" upgrade --refresh -y

    info "Fedora update completed."
}

# =============================================================================
# 2. Install dependencies
# =============================================================================

install_dependencies() {
    log "Installing dependencies..."

    pkg_install \
        curl \
        git \
        wget \
        unzip \
        tar \
        fontconfig \
        stow \
        "$COPR_PLUGIN"

    info "Dependencies installed."
}

# =============================================================================
# 3. Install DUX Modular Shell
# =============================================================================

install_dms() {
    log "Installing DUX Modular Shell..."

    if command_exists dms; then
        info "DMS is already installed."
        return 0
    fi

    curl -fsSL https://install.duxlabs.dev | sh

    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
    hash -r

    command_exists dms || {
        echo "DMS installation could not be verified."
        return 1
    }

    info "DMS installed successfully."
}

# =============================================================================
# 4. Configure COPR repositories
# =============================================================================

setup_repositories() {
    log "Configuring application repositories..."

    sudo "$PKG_MANAGER" copr enable -y "$ZEN_COPR"
    sudo "$PKG_MANAGER" copr enable -y "$YAZI_COPR"

    info "COPR repositories configured."
}

# =============================================================================
# 5. Install applications
# =============================================================================

install_applications() {
    log "Installing FedoraDux applications..."

    local packages=(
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
        tmux
        lazygit
        gh
        qutebrowser
        fontconfig
    )

    pkg_install "${packages[@]}"

    info "Applications installed."
}

# =============================================================================
# 6. Install JetBrainsMono Nerd Font
# =============================================================================

install_fonts() {
    log "Installing JetBrainsMono Nerd Font..."

    local font_dir="$HOME/.local/share/fonts/JetBrainsMono"
    local archive

    mkdir -p "$font_dir"

    if fc-list : family | grep -qi "JetBrainsMono Nerd Font"; then
        info "Font already installed."
        return 0
    fi

    archive="$(mktemp --suffix=.zip)"

    curl -fL --silent --show-error "$FONT_URL" -o "$archive"

    unzip -o "$archive" -d "$font_dir"
    rm -f "$archive"

    fc-cache -f

    fc-list : family | grep -qi "JetBrainsMono Nerd Font" || {
        echo "Font verification failed."
        return 1
    }

    info "Font installed."
}

# =============================================================================
# 7. Configure GNU Stow
# =============================================================================

install_dotfiles() {
    log "Configuring FedoraDux dotfiles..."

    command_exists stow || {
        echo "GNU Stow is not installed."
        return 1
    }

    local packages=(
        fastfetch
        kitty
        nvim
        zsh
        yazi
        hyprland
    )

    local available=()
    local package

    for package in "${packages[@]}"; do
        if [[ -d "$SCRIPT_DIR/$package" ]]; then
            available+=("$package")
        else
            info "Skipping missing package: $package"
        fi
    done

    if ((${#available[@]} == 0)); then
        warn "No Stow packages found."
        return 0
    fi

    log "Checking Stow conflicts..."

    if ! stow \
        --simulate \
        --restow \
        --dir="$SCRIPT_DIR" \
        --target="$HOME" \
        "${available[@]}"; then

        warn "Stow conflicts detected. Existing files will NOT be overwritten."
        return 1
    fi

    stow \
        --restow \
        --dir="$SCRIPT_DIR" \
        --target="$HOME" \
        "${available[@]}"

    info "Dotfiles configured successfully."
}

# =============================================================================
# 8. Enable DMS systemd integration
# =============================================================================

configure_dms() {
    log "Configuring DMS startup..."

    command_exists dms || {
        echo "DMS is not installed."
        return 1
    }

    dms systemd enable

    info "DMS systemd integration enabled."
}

# =============================================================================
# 9. Configure Zsh
# =============================================================================

configure_zsh() {
    log "Configuring Zsh..."

    command_exists zsh || {
        echo "Zsh is not installed."
        return 1
    }

    local zsh_path
    local current_shell

    zsh_path="$(command -v zsh)"
    current_shell="$(getent passwd "$(id -un)" | cut -d: -f7)"

    if ! grep -Fxq "$zsh_path" /etc/shells; then
        echo "$zsh_path is not registered in /etc/shells."
        return 1
    fi

    if [[ "$current_shell" == "$zsh_path" ]]; then
        info "Zsh is already your default shell."
        return 0
    fi

    chsh -s "$zsh_path"

    info "Zsh configured as default shell."
}

# =============================================================================
# 10. Verify installation
# =============================================================================

verify_installation() {
    log "Verifying FedoraDux..."

    local applications=(
        hyprland
        kitty
        dms
        zsh
        nvim
        yazi
        fastfetch
        stow
        tmux
        lazygit
        gh
    )

    local app

    for app in "${applications[@]}"; do
        if command_exists "$app"; then
            info "$app: installed"
        else
            warn "$app: not found"
        fi
    done
}

# =============================================================================
# 11. Install everything
# =============================================================================

install_everything() {
    update_system
    install_dependencies
    install_dms
    setup_repositories
    install_applications
    install_fonts
    install_dotfiles
    configure_dms
    configure_zsh
    verify_installation
}

# =============================================================================
# Interactive menu
# =============================================================================

show_menu() {
    clear

    printf "${CYAN}"
    cat <<'EOF'

  ______          __                  ____
 / ____/___  ____/ /___  _________   / __ \\
/ /_  / __ \/ __  / __ \/ ___/ __ \ / / / /
/ __/ / /_/ / /_/ / /_/ / /  / /_/ // /_/ /
/_/    \____/\__,_/\____/_/   \____/ \____/

              FedoraDux
       Fedora Linux Setup Manager

EOF
    printf "${RESET}"

    echo "  Version: $VERSION"
    echo "  Fedora:  $(rpm -E '%fedora')"
    echo "  User:    $(id -un)"
    echo
    echo "  ----------------------------------------"
    echo "  SYSTEM"
    echo "  ----------------------------------------"
    echo "  1. Update Fedora"
    echo "  2. Install basic dependencies"
    echo
    echo "  ----------------------------------------"
    echo "  DESKTOP"
    echo "  ----------------------------------------"
    echo "  3. Install DUX Modular Shell"
    echo "  4. Configure DMS startup"
    echo
    echo "  ----------------------------------------"
    echo "  APPLICATIONS"
    echo "  ----------------------------------------"
    echo "  5. Configure COPR repositories"
    echo "  6. Install applications"
    echo "  7. Install JetBrainsMono Nerd Font"
    echo
    echo "  ----------------------------------------"
    echo "  CONFIGURATION"
    echo "  ----------------------------------------"
    echo "  8. Configure GNU Stow dotfiles"
    echo "  9. Set Zsh as default shell"
    echo
    echo "  ----------------------------------------"
    echo "  OTHER"
    echo "  ----------------------------------------"
    echo " 10. Verify installation"
    echo " 11. Install EVERYTHING"
    echo " 12. View installation log"
    echo " 13. Reboot system"
    echo "  0. Exit"
    echo
    echo "  ----------------------------------------"
}

# =============================================================================
# Menu runner
# =============================================================================

run_menu() {
    local choice

    while true; do
        show_menu

        read -rp "  Select an option: " choice

        case "$choice" in
            1)  update_system; pause ;;
            2)  install_dependencies; pause ;;
            3)  install_dms; pause ;;
            4)  configure_dms; pause ;;
            5)  setup_repositories; pause ;;
            6)  install_applications; pause ;;
            7)  install_fonts; pause ;;
            8)  install_dotfiles; pause ;;
            9)  configure_zsh; pause ;;
            10) verify_installation; pause ;;
            11)
                if install_everything; then
                    log "Full FedoraDux setup completed."
                else
                    warn "Some installation steps failed."
                fi
                pause
                ;;
            12)
                less "$LOG_FILE" 2>/dev/null || cat "$LOG_FILE"
                pause
                ;;
            13)
                read -rp "Reboot now? [y/N]: " answer
                if [[ "$answer" =~ ^[Yy]$ ]]; then
                    sudo reboot
                fi
                ;;
            0)
                log "Goodbye!"
                exit 0
                ;;
            *)
                warn "Invalid option."
                pause
                ;;
        esac
    done
}

# =============================================================================
# Main
# =============================================================================

main() {
    check_system
    run_menu
}

main "$@"
