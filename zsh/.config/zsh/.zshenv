# ============================================================
# XDG BASE DIRECTORIES
# Fedora Linux | Zsh
# ============================================================

# Configuration
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

# Application data
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# Cache
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# State
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Zsh configuration directory
export ZDOTDIR="${ZDOTDIR:-$XDG_CONFIG_HOME/zsh}"
