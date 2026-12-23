# Shell: Zsh
# Plugin manager: Zinit
# Prompt: Powerlevel10k with instant prompt
# Completion: compinit + fzf-tab
# Suggestions: zsh-autosuggestions
# Syntax highlighting: fast-syntax-highlighting
# Fuzzy finder: fzf
# Navigation: zoxide, Yazi
# Utilities: eza, bat, ripgrep
# Package manager: DNF5 / DNF

# ============================================================
# ULTIMATE ZSH CONFIGURATION
# Fedora Linux | Zinit | Powerlevel10k
# Developer Environment | Performance | Productivity
# ============================================================

[[ -o interactive ]] || return

if [[ -n "$TMUX" ]]; then
  if [[ "$(tmux show-environment -t "$TMUX_PANE" FASTFETCH_SHOWN 2>/dev/null)" != "FASTFETCH_SHOWN=1" ]]; then
    tmux set-environment FASTFETCH_SHOWN 1
    (( $+commands[fastfetch] )) && fastfetch
  fi
else
  if [[ -z "$FASTFETCH_SHOWN" ]] && (( $+commands[fastfetch] )); then
    export FASTFETCH_SHOWN=1
    fastfetch
  fi
fi
# ------------------------------------------------------------
# XDG DIRECTORIES
# ------------------------------------------------------------

: ${XDG_CONFIG_HOME:="$HOME/.config"}
: ${XDG_DATA_HOME:="$HOME/.local/share"}
: ${XDG_CACHE_HOME:="$HOME/.cache"}
: ${XDG_STATE_HOME:="$HOME/.local/state"}
: ${ZDOTDIR:="$XDG_CONFIG_HOME/zsh"}

export XDG_CONFIG_HOME XDG_DATA_HOME
export XDG_CACHE_HOME XDG_STATE_HOME ZDOTDIR

# ------------------------------------------------------------
# POWERLEVEL10K INSTANT PROMPT
# ------------------------------------------------------------

if [[ -r "$XDG_CACHE_HOME"/p10k-instant-prompt-"${(%):-%n}".zsh ]]; then
  source "$XDG_CACHE_HOME"/p10k-instant-prompt-"${(%):-%n}".zsh
fi
# ------------------------------------------------------------
# ENVIRONMENT
# ------------------------------------------------------------

# Default applications
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"

# Less configuration
export LESS="-R"

# Locale
export LANG="en_US.UTF-8"

# ------------------------------------------------------------
# ZINIT
# ------------------------------------------------------------

export ZINIT_HOME="$XDG_DATA_HOME/zinit/zinit.git"

if [[ ! -f "$ZINIT_HOME/zinit.zsh" ]]; then
  command mkdir -p "${ZINIT_HOME:h}"

  command git clone --depth=1 \
    https://github.com/zdharma-continuum/zinit \
    "$ZINIT_HOME" || return 1
fi

source "$ZINIT_HOME/zinit.zsh"

autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# ------------------------------------------------------------
# POWERLEVEL10K
# ------------------------------------------------------------

zinit ice depth=1
zinit light romkatv/powerlevel10k

# ------------------------------------------------------------
# COMPLETION SYSTEM
# ------------------------------------------------------------

autoload -Uz compinit

command mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Completion groups
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# Completion colors
[[ -n "$LS_COLORS" ]] &&
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ------------------------------------------------------------
# FZF TAB COMPLETION
# ------------------------------------------------------------
#fzf completion integration
zinit light Aloxaf/fzf-tab

# Autosuggestions
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#b0b0b0'
zinit light zsh-users/zsh-autosuggestions

# Better history search
zinit light zdharma-continuum/history-search-multi-word

# Git aliases
#zinit snippet OMZP::git
# ------------------------------------------------------------
# SHELL OPTIONS
# ------------------------------------------------------------

# Directory navigation
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# Interactive behavior
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# Globbing
setopt EXTENDED_GLOB
setopt NO_CASE_GLOB

# Prompt
setopt PROMPT_SUBST

# ------------------------------------------------------------
# HISTORY CONFIGURATION
# ------------------------------------------------------------

# History file
HISTFILE="$XDG_CONFIG_HOME/zsh/history"

# History size
HISTSIZE=100000
SAVEHIST=100000

# Create history directory
command mkdir -p "${HISTFILE:h}"

# History behavior
setopt SHARE_HISTORY

# History cleanup
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# ------------------------------------------------------------
# NAVIGATION
# ------------------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# ------------------------------------------------------------
# ZOXIDE
# ------------------------------------------------------------

if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# ------------------------------------------------------------
# EZA
# ------------------------------------------------------------

if (( $+commands[eza] )); then

    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -lh --icons=auto --git --group-directories-first'
    alias la='eza -lah --icons=auto --git --group-directories-first'
    alias l='eza -1 --icons=auto'

    # Tree
    alias lt='eza --tree --icons=auto'
    alias lt2='eza --tree --level=2 --icons=auto'
    alias lt3='eza --tree --level=3 --icons=auto'

    # Sorting
    alias lnew='eza -lah --sort=modified --icons=auto'
    alias lsize='eza -lah --sort=size --icons=auto'

    # File types
    alias ldir='eza -D --icons=auto'
    alias lfile='eza -f --icons=auto'

    # Git
    alias lg='eza -lah --git --icons=auto'

fi

# BAT
if (( $+commands[bat] )); then
    alias cat='bat --paging=never'
fi

alias cat='bat --paging=never'
alias catp='bat'

# ------------------------------------------------------------
# RIPGREP (RG)
# ------------------------------------------------------------

alias rg='rg --smart-case --hidden --glob "!.git"'

# Search files by content
alias rgi='rg --ignore-case'

# Search filenames
alias rgf='rg --files --hidden --glob "!.git"'

# Search including line numbers
alias rgl='rg --line-number'

# ------------------------------------------------------------
# YAZI
# ------------------------------------------------------------

if (( $+commands[yazi] )); then

  function y() {
    local tmp
    tmp="$(mktemp "${TMPDIR:-/tmp}/yazi-cwd.XXXXXX")" || return 1

    command yazi "$@" --cwd-file="$tmp"
    local yazi_status=$?

    if [[ -f "$tmp" ]]; then
      local cwd
      cwd="$(<"$tmp")"

      if [[ -n "$cwd" && -d "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd"
      fi
    fi

    command rm -f -- "$tmp"

    return $yazi_status
  }

fi

# ------------------------------------------------------------
# 19. FEDORA DNF
# ------------------------------------------------------------

if (( $+commands[dnf5] )); then

  alias update='sudo dnf5 upgrade --refresh'
  alias install='sudo dnf5 install'
  alias remove='sudo dnf5 remove'

elif (( $+commands[dnf] )); then

  alias update='sudo dnf upgrade --refresh'
  alias install='sudo dnf install'
  alias remove='sudo dnf remove'

fi

# ------------------------------------------------------------
# FZF INITIALIZATION
# ------------------------------------------------------------

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# ------------------------------------------------------------
# 23. FZF-TAB CONFIGURATION
# ------------------------------------------------------------

zstyle ':fzf-tab:*' switch-group ',' '.'

zstyle ':fzf-tab:complete:cd:*' fzf-preview \
  'eza --tree --level=2 --icons=auto $realpath 2>/dev/null'

zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview \
  'eza --tree --level=2 --icons=auto $realpath 2>/dev/null'

zstyle ':fzf-tab:*' fzf-flags \
  --height=60% \
  --border=rounded \
  --layout=reverse

# ------------------------------------------------------------
# FAST SYNTAX HIGHLIGHTING
# MUST BE LAST AMONG INTERACTIVE HIGHLIGHTING PLUGINS
# ------------------------------------------------------------

zinit light zdharma-continuum/fast-syntax-highlighting

alias reload='source "$ZDOTDIR/.zshrc"'
alias zshconfig='$EDITOR "$ZDOTDIR/.zshrc"'
alias p10kconfig='$EDITOR "$ZDOTDIR/.p10k.zsh"'
alias aliases='$EDITOR "$ZDOTDIR/.zsh_aliases"'

# ------------------------------------------------------------
# 25. POWERLEVEL10K CONFIGURATION
# ------------------------------------------------------------

[[ ! -f "$ZDOTDIR/.p10k.zsh" ]] ||
  source "$ZDOTDIR/.p10k.zsh"

# Backward compatibility with the original location.
if [[ ! -f "$ZDOTDIR/.p10k.zsh" && -f "$HOME/.p10k.zsh" ]]; then
  source "$HOME/.p10k.zsh"
fi

# ============================================================
# END OF ULTIMATE ZSH CONFIGURATION
# ============================================================
