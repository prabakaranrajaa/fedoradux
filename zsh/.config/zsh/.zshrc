#Firest create new file ~/.zshenv

# # ------------------------------------------------------------
# # XDG BASE DIRECTORIES
# # Fedora Linux | Zsh
# # ------------------------------------------------------------
#
# # Configuration
# export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
#
# # Application data
# export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
#
# # Cache
# export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
#
# # State
# export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
#
# # Zsh configuration directory
# export ZDOTDIR="${ZDOTDIR:-$XDG_CONFIG_HOME/zsh}"

# ------------------------------------------------------------
# ULTIMATE ZSH CONFIGURATION
# Fedora Linux | Zinit | Powerlevel10k
# ------------------------------------------------------------

[[ -o interactive ]] || return

# ------------------------------------------------------------
# 01. FASTFETCH
# Once per tmux session or normal terminal environment
# ------------------------------------------------------------

if (( $+commands[fastfetch] )); then

    if [[ -n "$TMUX" ]] && (( $+commands[tmux] )); then

        if [[ "$(tmux show-environment FASTFETCH_SHOWN 2>/dev/null)" != "FASTFETCH_SHOWN=1" ]]; then

            if tmux set-environment FASTFETCH_SHOWN 1 2>/dev/null; then
                fastfetch
            fi

        fi

    elif [[ -z "$FASTFETCH_SHOWN" ]]; then

        export FASTFETCH_SHOWN=1
        fastfetch

    fi

fi



# ------------------------------------------------------------
# 02. POWERLEVEL10K INSTANT PROMPT
# ------------------------------------------------------------

if [[ -r "$XDG_CACHE_HOME"/p10k-instant-prompt-"${(%):-%n}".zsh ]]; then
    source "$XDG_CACHE_HOME"/p10k-instant-prompt-"${(%):-%n}".zsh
fi

# ------------------------------------------------------------
# 03. ENVIRONMENT
# ------------------------------------------------------------

export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"
export LESS="-R"
export LANG="en_US.UTF-8"

# ------------------------------------------------------------
# 04. ZINIT PLUGIN MANAGER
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
# 05. POWERLEVEL10K
# ------------------------------------------------------------

zinit ice depth=1
zinit light romkatv/powerlevel10k

# ------------------------------------------------------------
# 06. COMPLETION SYSTEM
# ------------------------------------------------------------

autoload -Uz compinit

command mkdir -p "$XDG_CACHE_HOME/zsh"

compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

# Completion behavior
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

[[ -n "$LS_COLORS" ]] &&
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ------------------------------------------------------------
# 07. FZF-TAB
# ------------------------------------------------------------

zinit light Aloxaf/fzf-tab

# ------------------------------------------------------------
# 08. AUTOSUGGESTIONS
# ------------------------------------------------------------

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#b0b0b0'
zinit light zsh-users/zsh-autosuggestions

# ------------------------------------------------------------
# 09. HISTORY SEARCH
# ------------------------------------------------------------

zinit light zdharma-continuum/history-search-multi-word

# ------------------------------------------------------------
# 10. ZSH OPTIONS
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
setopt GLOB_DOTS

# Prompt
setopt PROMPT_SUBST

# ------------------------------------------------------------
# 11. HISTORY CONFIGURATION
# ------------------------------------------------------------

HISTFILE="$XDG_CONFIG_HOME/zsh/history"

HISTSIZE=100000
SAVEHIST=100000

command mkdir -p "${HISTFILE:h}"

setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# ------------------------------------------------------------
# 12. DIRECTORY NAVIGATION
# ------------------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias vi=nvim

# ------------------------------------------------------------
# 13. ZOXIDE
# ------------------------------------------------------------

if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# ------------------------------------------------------------
# 14. EZA
# ------------------------------------------------------------

if (( $+commands[eza] )); then

    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -lh --icons=auto --git --group-directories-first'
    alias la='eza -lah --icons=auto --git --group-directories-first'
    alias l='eza -1 --icons=auto'

    # Tree
    alias lt='eza --all --tree --level=1 --icons=auto'
    alias lt2='eza --all --tree --level=2 --icons=auto'
    alias lt3='eza --all --tree --level=3 --icons=auto'
    alias lt.='eza --all --tree --icons=auto'

    # Sorting
    alias lnew='eza -lah --sort=modified --icons=auto'
    alias lsize='eza -lah --sort=size --icons=auto'

    # File types
    alias ldir='eza -D --icons=auto'
    alias lfile='eza -f --icons=auto'

    # Git
    alias lg='eza -lah --git --icons=auto'

fi

# ------------------------------------------------------------
# 15. BAT
# ------------------------------------------------------------

if (( $+commands[bat] )); then
    alias cat='bat --paging=never'
    alias catp='bat'
fi

# ------------------------------------------------------------
# 16. RIPGREP
# ------------------------------------------------------------

alias rgh='rg --smart-case --hidden --glob "!.git"'
alias rgi='rg --ignore-case'
alias rgf='rg --files --hidden --glob "!.git"'
alias rgl='rg --line-number'

# ------------------------------------------------------------
# 17. YAZI FILE MANAGER
# ------------------------------------------------------------

if (( $+commands[yazi] )); then

    function y() {
      local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
      command yazi "$@" --cwd-file="$tmp"
      IFS= read -r -d '' cwd < "$tmp"
      [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
      command rm -f -- "$tmp"
    }

fi

# ------------------------------------------------------------
# 18. FEDORA PACKAGE MANAGER
# ------------------------------------------------------------

if (( $+commands[dnf5] )); then

    alias update='sudo dnf5 upgrade --refresh'
    alias install='sudo dnf5 install'
    alias remove='sudo dnf5 remove'
    alias search='dnf5 search'
    alias info='dnf5 info'
    alias clean='sudo dnf5 clean all'

elif (( $+commands[dnf] )); then

    alias update='sudo dnf upgrade --refresh'
    alias install='sudo dnf install'
    alias remove='sudo dnf remove'
    alias search='dnf search'
    alias info='dnf info'
    alias clean='sudo dnf clean all'

fi

# ------------------------------------------------------------
# 19. FZF CONFIGURATION
# ------------------------------------------------------------

if (( $+commands[fzf] )); then

    # Initialization
    source <(fzf --zsh)

    # Appearance
    export FZF_DEFAULT_OPTS="
        --height=65%
        --layout=reverse
        --border=rounded
        --margin=1
        --padding=1
        --info=inline
        --scrollbar=│
        --marker='>'
        --pointer='▶'
        --prompt='❯ '
        --separator='─'
        --color=fg:#c0caf5,bg:#1a1b26
        --color=hl:#7aa2f7,fg+:#c0caf5,bg+:#24283b
        --color=hl+:#bb9af7,info:#7dcfff
        --color=prompt:#7aa2f7,pointer:#bb9af7
        --color=marker:#9ece6a,spinner:#e0af68
        --color=header:#9ece6a,border:#565f89
    "

    # File search
    if (( $+commands[rg] )); then
        export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
    elif (( $+commands[fd] )); then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    else
        export FZF_DEFAULT_COMMAND='find . -type f -not -path "*/.git/*"'
    fi

    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

    # File preview
    if (( $+commands[bat] )); then
        export FZF_CTRL_T_OPTS="
            --preview 'bat --color=always --style=numbers --line-range=:150 {} 2>/dev/null'
            --preview-window=right:55%:wrap
        "
    fi

    # Directory search
    if (( $+commands[fd] )); then
        export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
    else
        export FZF_ALT_C_COMMAND='find . -type d -not -path "*/.git/*"'
    fi

    # Directory preview
    if (( $+commands[eza] )); then
        export FZF_ALT_C_OPTS="
            --preview 'eza --tree --level=2 --icons=auto --color=always {} 2>/dev/null'
            --preview-window=right:55%:wrap
        "
    else
        export FZF_ALT_C_OPTS="
            --preview 'ls -la {} 2>/dev/null'
            --preview-window=right:55%:wrap
        "
    fi

    # History search
    export FZF_CTRL_R_OPTS="
        --height=50%
        --layout=reverse
        --border=rounded
        --preview-window=hidden
        --prompt='History ❯ '
    "

    # Completion
    export FZF_COMPLETION_TRIGGER='**'
    export FZF_COMPLETION_OPTS="
        --border=rounded
        --height=60%
    "

    # General fuzzy finder
    alias ff='fzf'

    # Open file in Neovim
    function fv() {
        local file

        file="$(fzf --no-multi \
            --preview 'bat --color=always --style=numbers --line-range=:150 {} 2>/dev/null' \
            --preview-window=right:55%)" || return 0

        [[ -n "$file" ]] && nvim -- "$file"
    }

    # Find directory and enter
    function fcd() {
        local dir

        if (( $+commands[fd] )); then
            dir="$(fd --type d --hidden --exclude .git 2>/dev/null | fzf)" || return
        else
            dir="$(find . -type d -not -path '*/.git/*' 2>/dev/null | fzf)" || return
        fi

        [[ -n "$dir" ]] && builtin cd -- "$dir"
    }

    # Search files
    function frg() {
        local file

        if (( $+commands[rg] )); then
            file="$(rg --files --hidden --glob '!.git' | fzf \
                --preview 'bat --color=always --style=numbers --line-range=:150 {} 2>/dev/null' \
                --preview-window=right:55%)" || return
        else
            file="$(find . -type f -not -path '*/.git/*' | fzf)" || return
        fi

        [[ -n "$file" ]] && nvim -- "$file"
    }

    # Git files
    function fgit() {
        git ls-files --cached --others --exclude-standard 2>/dev/null | fzf
    }

    # Running processes
    function fps() {
        ps -ef | fzf --header-lines=1
    }

    # Command history
    function fh() {
        fc -rl 1 | fzf --no-sort --tac
    }

    # Environment variables
    function fenv() {
        env | fzf
    }

    # Installed packages
    function fpkg() {
        if (( $+commands[dnf5] )); then
            dnf5 list --installed | fzf
        elif (( $+commands[dnf] )); then
            dnf list installed | fzf
        fi
    }

fi

# ------------------------------------------------------------
# 20. FZF-TAB CONFIGURATION
# ------------------------------------------------------------

if (( $+commands[fzf] )); then

    # Group navigation
    zstyle ':fzf-tab:*' switch-group ',' '.'

    # Interface
    zstyle ':fzf-tab:*' fzf-flags \
        --height=65% \
        --layout=reverse \
        --border=rounded \
        --margin=1 \
        --padding=1 \
        --info=inline \
        --marker='>' \
        --pointer='▶'

    # Preview window
    zstyle ':fzf-tab:*' fzf-preview-window \
        'right:55%:wrap:border-left'

    # File and directory preview
    zstyle ':fzf-tab:complete:*:*' fzf-preview '
        if [[ -d "$realpath" ]]; then
            if (( $+commands[eza] )); then
                eza --tree --level=3 --all \
                    --icons=always --color=always \
                    --group-directories-first "$realpath" 2>/dev/null
            else
                ls -la "$realpath" 2>/dev/null
            fi

        elif [[ -f "$realpath" ]]; then
            case "$realpath:l" in
                *.png|*.jpg|*.jpeg|*.webp|*.gif|*.bmp|*.avif)
                    if (( $+commands[chafa] )); then
                        chafa --format symbols --colors full \
                            --size 60x25 "$realpath" 2>/dev/null
                    fi
                    ;;
                *)
                    if (( $+commands[bat] )); then
                        bat --color=always --style=numbers \
                            --line-range=:100 "$realpath" 2>/dev/null
                    else
                        cat "$realpath" 2>/dev/null
                    fi
                    ;;
            esac
        fi
    '

    # Git preview
    if (( $+commands[git] )); then
        zstyle ':fzf-tab:complete:git-checkout:*' fzf-preview \
            'git log -8 --oneline --decorate --color=always "$word" 2>/dev/null'
    fi

    # Process preview
    zstyle ':fzf-tab:complete:kill:*' fzf-preview \
        'ps -p "$word" -o pid,ppid,stat,comm,args 2>/dev/null'

    # DNF preview
    if (( $+commands[dnf5] )); then
        zstyle ':fzf-tab:complete:dnf5:*' fzf-preview \
            'dnf5 info "$word" 2>/dev/null'
    elif (( $+commands[dnf] )); then
        zstyle ':fzf-tab:complete:dnf:*' fzf-preview \
            'dnf info "$word" 2>/dev/null'
    fi

    # Search query
    zstyle ':fzf-tab:*' query-string prefix

fi

# ------------------------------------------------------------
# 21. FAST SYNTAX HIGHLIGHTING
# Load LAST among interactive highlighting plugins
# ------------------------------------------------------------

zinit light zdharma-continuum/fast-syntax-highlighting

# ------------------------------------------------------------
# 22. CUSTOM CONFIGURATION ALIASES
# ------------------------------------------------------------

alias reload='source "$ZDOTDIR/.zshrc"'
alias zshconfig='$EDITOR "$ZDOTDIR/.zshrc"'
alias p10kconfig='$EDITOR "$ZDOTDIR/.p10k.zsh"'
alias aliases='$EDITOR "$ZDOTDIR/.zsh_aliases"'

# Load custom aliases
[[ -f "$ZDOTDIR/.zsh_aliases" ]] &&
    source "$ZDOTDIR/.zsh_aliases"

# ------------------------------------------------------------
# 23. POWERLEVEL10K CONFIGURATION
# ------------------------------------------------------------

if [[ -f "$ZDOTDIR/.p10k.zsh" ]]; then
    source "$ZDOTDIR/.p10k.zsh"
elif [[ -f "$HOME/.p10k.zsh" ]]; then
    source "$HOME/.p10k.zsh"
fi

# ------------------------------------------------------------
# END OF ULTIMATE ZSH CONFIGURATION
# ------------------------------------------------------------
