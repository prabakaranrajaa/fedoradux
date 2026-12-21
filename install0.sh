
#!/usr/bin/env bash

# =============================================================================
# FedoraDux 3.0.0
# Fedora 45 Minimal | DMS | Hyprland
# =============================================================================

set -Eeuo pipefail
IFS=$'\n\t'

readonly VERSION="3.0.0"
readonly FEDORA_VERSION="45"
readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly STATE_DIR="${HOME}/.local/state/fedoradux"
readonly LOG_FILE="${STATE_DIR}/install.log"
readonly DUX_INSTALL_URL="https://install.duxlabs.dev"
readonly FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

readonly ZEN_COPR="sneexy/zen-browser"
readonly YAZI_COPR="lihaohong/yazi"

PKG_MANAGER=""
COPR_READY=0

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

error() {
    printf "${RED}[ ERROR ]${RESET} %s\n" "$*" >&2
}

pause() {
    echo
    read -rp "Press Enter to continue..." _ || true
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

ask_yes_no() {
    local answer
    read -rp "$1 [y/N]: " answer || return 1
    [[ "$answer" =~ ^[Yy]$ ]]
}

# =============================================================================
# Error handling
# =============================================================================

on_error() {
    local status=$?
    local line=${BASH_LINENO[0]:-unknown}

    error "Installation failed."
    error "Line: $line"
    error "Exit code: $status"
    error "Log: $LOG_FILE"

    return "$status"
}

trap on_error ERR

# =============================================================================
# System validation
# =============================================================================

check_system() {
    log "Checking Fedora system..."

    if [[ $EUID -eq 0 ]]; then
        error "Do not run FedoraDux as root."
        return 1
    fi

    if [[ ! -f /etc/fedora-release ]]; then
        error "Fedora Linux is required."
        return 1
    fi

    local fedora_version
    fedora_version="$(rpm -E '%fedora')"

    if [[ "$fedora_version" != "$FEDORA_VERSION" ]]; then
        error "Fedora $FEDORA_VERSION required. Found Fedora $fedora_version."
        return 1
    fi

    for cmd in sudo rpm curl git; do
        command_exists "$cmd" || {
            error "Missing command: $cmd"
            return 1
        }
    done

    sudo -v

    if command_exists dnf5; then
        PKG_MANAGER="dnf5"
    else
        PKG_MANAGER="dnf"
    fi

    info "User: $(id -un)"
    info "Fedora: $fedora_version"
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
# 2. Basic dependencies
# =============================================================================

install_dependencies() {
    log "Installing basic dependencies..."

    pkg_install \
        curl \
        wget \
        git \
        unzip \
        zip \
        tar \
        fontconfig \
        stow \
        zsh

    info "Dependencies installed."
}

# =============================================================================
# 3. Official Dux installer
# =============================================================================

install_dux() {
    log "Starting official Dux installer..."

    if command_exists dms; then
        info "DMS is already installed."

        if ! ask_yes_no "Run Dux installer again?"; then
            return 0
        fi
    fi

    local temp_dir
    temp_dir="$(mktemp -d)"

    local installer="$temp_dir/dux-installer.sh"

    curl -fL --retry 3 \
        "$DUX_INSTALL_URL" \
        -o "$installer"

    if [[ ! -s "$installer" ]]; then
        rm -rf "$temp_dir"
        error "Dux installer download failed."
        return 1
    fi

    echo
    echo "OFFICIAL DUX INSTALLER"
    echo "Select Hyprland as window manager."
    echo "Select Kitty as terminal."
    echo "Follow the installer prompts."
    echo

    pause

    bash "$installer"
    local status=$?

    rm -rf "$temp_dir"

    if (( status != 0 )); then
        error "Dux installation failed."
        return "$status"
    fi

    hash -r

    if ! command_exists dms; then
        error "DMS command not found. Check installer output and PATH."
        return 1
    fi

    info "Dux installation completed."
}


# =============================================================================
# 4. COPR repositories
# =============================================================================

setup_repositories() {
    log "Configuring optional COPR repositories..."

    if ! ask_yes_no "Enable Zen Browser and Yazi COPRs?"; then
        return 0
    fi

    if [[ "$PKG_MANAGER" == "dnf5" ]]; then
        pkg_install dnf5-plugins
    else
        pkg_install dnf-plugins-core
    fi

    if sudo "$PKG_MANAGER" copr enable -y "$ZEN_COPR" &&
       sudo "$PKG_MANAGER" copr enable -y "$YAZI_COPR"; then
        COPR_READY=1
        info "COPR repositories enabled."
    else
        warn "One or more COPR repositories failed."
    fi
}

# =============================================================================
# 5. Additional applications
# =============================================================================

install_applications() {
    log "Installing FedoraDux applications..."

    local packages=(
        neovim
        zsh
        stow
        git
        curl
        wget
        unzip
        zip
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
        NetworkManager
        wl-clipboard
        brightnessctl
        playerctl
        pavucontrol
        grim
        slurp
    )

    pkg_install "${packages[@]}"

    if (( COPR_READY == 1 )); then
        pkg_install zen-browser || warn "Zen Browser installation skipped."
        pkg_install yazi || warn "Yazi installation skipped."
    fi

    info "Applications installed."
}

# =============================================================================
# 6. Nerd Font
# =============================================================================

install_fonts() {
    log "Installing JetBrainsMono Nerd Font..."

    local font_dir="$HOME/.local/share/fonts/JetBrainsMono"
    local temp_dir
    temp_dir="$(mktemp -d)"

    mkdir -p "$font_dir"

    if fc-list : family 2>/dev/null |
        grep -qi "JetBrainsMono Nerd Font"; then
        info "Font already installed."
        rm -rf "$temp_dir"
        return 0
    fi

    local archive="$temp_dir/JetBrainsMono.zip"

    curl -fL --retry 3 "$FONT_URL" -o "$archive"

    unzip -o "$archive" -d "$font_dir"

    fc-cache -f "$font_dir"

    rm -rf "$temp_dir"

    if ! fc-match "JetBrainsMono Nerd Font" >/dev/null 2>&1; then
        error "Font verification failed."
        return 1
    fi

    info "JetBrainsMono Nerd Font installed."
}

# =============================================================================
# 7. GNU Stow dotfiles
# =============================================================================

install_dotfiles() {
    log "Configuring FedoraDux dotfiles..."

    command_exists stow || {
        error "GNU Stow not installed."
        return 1
    }

    # DMS owns Hyprland and Kitty defaults.
    # FedoraDux does not overwrite those configurations.

    local packages=(
        fastfetch
        nvim
        zsh
        yazi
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

    if ! stow \
        --simulate \
        --restow \
        --dir="$SCRIPT_DIR" \
        --target="$HOME" \
        "${available[@]}"; then

        warn "Stow conflicts detected. No files overwritten."
        return 0
    fi

    stow \
        --restow \
        --dir="$SCRIPT_DIR" \
        --target="$HOME" \
        "${available[@]}"

    info "Dotfiles configured."
}

# =============================================================================
# 8. Zsh
# =============================================================================

configure_zsh() {
    log "Configuring Zsh..."

    command_exists zsh || {
        error "Zsh is not installed."
        return 1
    }

    local zsh_path
    local current_shell

    zsh_path="$(command -v zsh)"
    current_shell="$(getent passwd "$(id -un)" | cut -d: -f7)"

    if ! grep -Fxq "$zsh_path" /etc/shells; then
        warn "Zsh is not registered in /etc/shells."
        return 0
    fi

    if [[ "$current_shell" == "$zsh_path" ]]; then
        info "Zsh already configured."
        return 0
    fi

    if ask_yes_no "Set Zsh as your default shell?"; then
        chsh -s "$zsh_path"
        info "Zsh configured."
    fi
}

# =============================================================================
# 9. NetworkManager
# =============================================================================

configure_network() {
    log "Checking NetworkManager..."

    if ! command_exists nmcli; then
        warn "NetworkManager not found."
        return 0
    fi

    sudo systemctl enable --now NetworkManager

    info "NetworkManager enabled."
}


# =============================================================================
# 10. Verification
# =============================================================================

verify_installation() {
    log "Verifying FedoraDux..."

    local applications=(
        dms
        Hyprland
        kitty
        zsh
        nvim
        yazi
        fastfetch
        stow
        tmux
        lazygit
        gh
        mpv
        eza
        zoxide
    )

    local app
    local missing=0

    for app in "${applications[@]}"; do
        if command_exists "$app"; then
            info "$app: installed"
        else
            warn "$app: not found"
            ((missing += 1))
        fi
    done

    echo

    if (( missing == 0 )); then
        log "All checked applications are available."
    else
        warn "$missing application(s) not found."
    fi
}

# =============================================================================
# 11. Install everything
# =============================================================================

install_everything() {
    log "Starting complete FedoraDux installation..."

    update_system
    install_dependencies
    install_dux
    setup_repositories
    install_applications
    install_fonts
    install_dotfiles
    configure_zsh
    configure_network
    verify_installation

    log "FedoraDux installation completed."
}

# =============================================================================
# 12. Menu
# =============================================================================

show_menu() {
    clear

    printf "${CYAN}"

    cat <<'EOF'

    ______          __                  ____
   / ____/___  ____/ /___  _________   / __ \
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
    echo "  3. Run official Dux installer"
    echo
    echo "  ----------------------------------------"
    echo "  APPLICATIONS"
    echo "  ----------------------------------------"
    echo "  4. Configure optional COPR repositories"
    echo "  5. Install applications"
    echo "  6. Install JetBrainsMono Nerd Font"
    echo
    echo "  ----------------------------------------"
    echo "  CONFIGURATION"
    echo "  ----------------------------------------"
    echo "  7. Configure GNU Stow dotfiles"
    echo "  8. Configure Zsh"
    echo "  9. Configure NetworkManager"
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
# 13. Menu runner
# =============================================================================

run_menu() {
    local choice

    while true; do
        show_menu

        read -rp "  Select an option: " choice || break

        case "$choice" in
            1)
                update_system
                pause
                ;;

            2)
                install_dependencies
                pause
                ;;

            3)
                install_dux
                pause
                ;;

            4)
                setup_repositories
                pause
                ;;

            5)
                install_applications
                pause
                ;;

            6)
                install_fonts
                pause
                ;;

            7)
                install_dotfiles
                pause
                ;;

            8)
                configure_zsh
                pause
                ;;

            9)
                configure_network
                pause
                ;;

            10)
                verify_installation
                pause
                ;;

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
                if ask_yes_no "Reboot system now?"; then
                    sudo systemctl reboot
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
# MAIN
# =============================================================================

main() {
    check_system
    run_menu
}

main "$@"
