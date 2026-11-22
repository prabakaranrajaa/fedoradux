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
# 1. XDG DIRECTORIES
# ------------------------------------------------------------

: ${XDG_CONFIG_HOME:="$HOME/.config"}
: ${XDG_DATA_HOME:="$HOME/.local/share"}
: ${XDG_CACHE_HOME:="$HOME/.cache"}
: ${XDG_STATE_HOME:="$HOME/.local/state"}
: ${ZDOTDIR:="$XDG_CONFIG_HOME/zsh"}

export XDG_CONFIG_HOME XDG_DATA_HOME
export XDG_CACHE_HOME XDG_STATE_HOME ZDOTDIR

# ------------------------------------------------------------
# 2. POWERLEVEL10K INSTANT PROMPT
# ------------------------------------------------------------

if [[ -r "$XDG_CACHE_HOME"/p10k-instant-prompt-"${(%):-%n}".zsh ]]; then
  source "$XDG_CACHE_HOME"/p10k-instant-prompt-"${(%):-%n}".zsh
fi

# ------------------------------------------------------------
# 3. ENVIRONMENT
# ------------------------------------------------------------

export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"
export LESS="-R"

export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# ------------------------------------------------------------
# 3. PATH
# ------------------------------------------------------------

# Unique PATH entries
typeset -U path PATH

# Rust
[[ -d "$HOME/.cargo/bin" ]] &&
  path=("$HOME/.cargo/bin" $path)

# Go
[[ -d "$HOME/go/bin" ]] &&
  path=("$HOME/go/bin" $path)

# Bun
if [[ -d "$HOME/.bun/bin" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  path=("$BUN_INSTALL/bin" $path)
fi

# ------------------------------------------------------------
# 5. ZINIT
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
# 6. POWERLEVEL10K
# ------------------------------------------------------------

zinit ice depth=1
zinit light romkatv/powerlevel10k

# ------------------------------------------------------------
# 7. SHELL OPTIONS
# ------------------------------------------------------------

setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

setopt INTERACTIVE_COMMENTS
setopt NO_BEEP
setopt EXTENDED_GLOB
setopt NO_CASE_GLOB

setopt PROMPT_SUBST

# ------------------------------------------------------------
# 8. HISTORY
# ------------------------------------------------------------

HISTFILE="$XDG_CONFIG_HOME/zsh/history"

HISTSIZE=100000
SAVEHIST=100000

command mkdir -p "${HISTFILE:h}"

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# Capture commands before execution.
# Return 2 keeps them out of automatic history saving.
function zshaddhistory() {
  emulate -L zsh

  LASTHIST=${1//$'\\\n'/}

  return 2
}

# Save successful commands after execution.
function _save_successful_history() {
  local cmd_status=$?

  if (( cmd_status == 0 )) &&
     [[ -n ${LASTHIST//[[:space:]]/} && -n "$HISTFILE" ]]; then

    print -sr -- "${LASTHIST%%$'\n'}"
  fi

  LASTHIST=""
}

autoload -Uz add-zsh-hook

# Register only once.
add-zsh-hook -d precmd _save_successful_history 2>/dev/null
add-zsh-hook precmd _save_successful_history

# ------------------------------------------------------------
# 9. COMPLETION
# ------------------------------------------------------------

autoload -Uz compinit

command mkdir -p "$XDG_CACHE_HOME/zsh"

compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

[[ -n "$LS_COLORS" ]] &&
  zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ------------------------------------------------------------
# 10. ZINIT PLUGINS
# ------------------------------------------------------------

# FZF completion integration
zinit light Aloxaf/fzf-tab

# Autosuggestions
zinit light zsh-users/zsh-autosuggestions

# Better history search
zinit light zdharma-continuum/history-search-multi-word

# Git aliases
zinit snippet OMZP::git

# ------------------------------------------------------------
# 11. NVM
# ------------------------------------------------------------

export NVM_LAZY_LOAD=true
export NVM_COMPLETION=true

zinit ice wait lucid
zinit light lukechilds/zsh-nvm

# ------------------------------------------------------------
# 12. FZF
# ------------------------------------------------------------

if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi

export FZF_DEFAULT_OPTS="
--height=60%
--layout=reverse
--border=rounded
--info=inline
--margin=1
--padding=1
--scrollbar='▌'
--marker='▌'
--pointer='▶'
--prompt='❯ '
--cycle
--color=fg:#c0caf5,bg:#1a1b26,hl:#7aa2f7
--color=fg+:#c0caf5,bg+:#292e42,hl+:#7dcfff
--color=info:#7aa2f7,prompt:#bb9af7,pointer:#bb9af7
--color=marker:#9ece6a,spinner:#bb9af7,header:#7dcfff
"

# CTRL+T
export FZF_CTRL_T_OPTS="
--multi
--preview 'if [[ -d {} ]]; then eza --tree --level=2 --icons=auto {}; else bat --color=always --style=numbers --line-range=:300 {}; fi'
--preview-window=right:60%:wrap
"

# CTRL+R
export FZF_CTRL_R_OPTS="
--height=60%
--layout=reverse
--border=rounded
--info=inline
--prompt='History ❯ '
--header='ENTER: Execute | ESC: Cancel'
--preview 'echo {}'
--preview-window=down:3:wrap
"

# ALT+C
export FZF_ALT_C_OPTS="
--preview 'eza --tree --level=2 --icons=auto {} 2>/dev/null || ls -la {}'
--preview-window=right:50%
"

# ------------------------------------------------------------
# 13. ZOXIDE
# ------------------------------------------------------------

if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# ------------------------------------------------------------
# 14. MODERN CLI
# ------------------------------------------------------------

# BAT
if (( $+commands[bat] )); then
  alias cat='bat --paging=never'
fi

# EZA
if (( $+commands[eza] )); then

  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --git --group-directories-first'
  alias la='eza -lah --icons=auto --git --group-directories-first'
  alias l='eza -1 --icons=auto'

  alias lt='eza --tree --icons=auto'
  alias lnew='eza -lah --sort=modified --icons=auto'
  alias lsize='eza -lah --sort=size --icons=auto'

  alias ldir='eza -D --icons=auto'
  alias lfile='eza -f --icons=auto'

  alias lg='eza -lah --git --icons=auto'

  alias lt2='eza --tree --level=2 --icons=auto'
  alias lt3='eza --tree --level=3 --icons=auto'

fi

alias grep='grep --color=auto'

# ------------------------------------------------------------
# 15. NAVIGATION
# ------------------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# ------------------------------------------------------------
# 16. DOCKER
# ------------------------------------------------------------

alias d='docker'
alias dc='docker compose'

alias dps='docker ps'
alias dpa='docker ps -a'
alias di='docker images'
alias dlog='docker logs -f'

# ------------------------------------------------------------
# 17. NODE.JS
# ------------------------------------------------------------

alias ni='npm install'
alias nr='npm run'
alias ns='npm start'
alias nt='npm test'
alias nb='npm run build'

alias pi='pnpm install'
alias pd='pnpm dev'
alias pb='pnpm build'

# ------------------------------------------------------------
# 18. YAZI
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

#foot -e zsh -c 'i=1; while tmux has-session -t "dev-$i" 2>/dev/null; do ((i++)); done; tmux new-session -s "dev-$i"'

# ------------------------------------------------------------
# 20. EXTERNAL CONFIGURATION
# ------------------------------------------------------------

[[ -f "$ZDOTDIR/.zsh_env" ]] &&
  source "$ZDOTDIR/.zsh_env"

[[ -f "$ZDOTDIR/.zsh_aliases" ]] &&
  source "$ZDOTDIR/.zsh_aliases"

[[ -f "$ZDOTDIR/.zsh_functions" ]] &&
  source "$ZDOTDIR/.zsh_functions"

# ------------------------------------------------------------
# 21. CONFIGURATION SHORTCUTS
# ------------------------------------------------------------

alias reload='source "$ZDOTDIR/.zshrc"'
alias zshconfig='$EDITOR "$ZDOTDIR/.zshrc"'
alias p10kconfig='$EDITOR "$ZDOTDIR/.p10k.zsh"'
alias aliases='$EDITOR "$ZDOTDIR/.zsh_aliases"'

# ------------------------------------------------------------
# 22. FZF INITIALIZATION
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
# 24. FAST SYNTAX HIGHLIGHTING
# MUST BE LAST AMONG INTERACTIVE HIGHLIGHTING PLUGINS
# ------------------------------------------------------------

zinit light zdharma-continuum/fast-syntax-highlighting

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
