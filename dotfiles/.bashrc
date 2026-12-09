# ~/.bashrc — translated from fish config (config.fish)
# Loaded by ~/.bash_profile for login shells and directly for interactive shells.

# ---------------------------------------------------------------------------
# ble.sh — fish-style line editor: inline (gray) autosuggestions from history,
# syntax highlighting, richer completion. Load early with --noattach; the
# matching `ble-attach` runs at the very end of this file.
# (Requires bash >= 4; safely skipped on macOS's ancient /bin/bash 3.2.)
# ---------------------------------------------------------------------------
if [[ $- == *i* && -t 0 && -t 1 && -z "${NO_BLE:-}" && ${BASH_VERSINFO[0]:-0} -ge 4 && -r "$HOME/.local/share/blesh/ble.sh" ]]; then
    source "$HOME/.local/share/blesh/ble.sh" --noattach
fi

# ---------------------------------------------------------------------------
# PATH (mirrors fish_add_path / set -gx PATH from config.fish)
# Helper: add a dir only if it exists and isn't already on PATH.
# ---------------------------------------------------------------------------
# prepend: strip any existing occurrence, then force the dir to the FRONT
# (so /opt/homebrew/bin reliably wins over a stale /usr/local/bin even when
#  macOS path_helper already put /usr/local/bin ahead of it).
_prepend_path() {
    [ -d "$1" ] || return
    local p=":$PATH:"; p="${p//:$1:/:}"; p="${p#:}"; p="${p%:}"
    PATH="$1${p:+:$p}"
}
_append_path()  { [ -d "$1" ] && case ":$PATH:" in *":$1:"*) ;; *) PATH="$PATH:$1";; esac; }

_prepend_path "$HOME/.local/bin"
_prepend_path "/usr/local/bin"
_prepend_path "/opt/homebrew/bin"
_append_path  "/Library/Java"

# Rust / Cargo  (provides ~/.cargo/bin — used by gopls LSP)
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Bun  (provides ~/.bun/bin — used by typescript-language-server LSP)
export BUN_INSTALL="$HOME/.bun"
_prepend_path "$BUN_INSTALL/bin"

# ---------------------------------------------------------------------------
# Java 21 — required by Maestro (needs JDK 17+)
# ---------------------------------------------------------------------------
if /usr/libexec/java_home -v 21 >/dev/null 2>&1; then
    export JAVA_HOME="$(/usr/libexec/java_home -v 21)"
    _append_path "$JAVA_HOME/bin"
fi

export PATH

# ---------------------------------------------------------------------------
# Editor + env
# ---------------------------------------------------------------------------
export EDITOR="nvim"
export GIT_EDITOR="$EDITOR"
export STARSHIP_LOG="error"

# colored man output
export LESS_TERMCAP_mb=$'\e[01;31m'
export LESS_TERMCAP_md=$'\e[01;38;5;74m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[38;5;246m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[04;38;5;146m'


# ---------------------------------------------------------------------------
# Interactive shell behavior (fish-like quality-of-life)
# ---------------------------------------------------------------------------
case "$-" in
*i*)
    shopt -s histappend         # append to history, don't overwrite
    shopt -s cmdhist            # multi-line commands as one history entry
    shopt -s checkwinsize       # keep $LINES/$COLUMNS correct after resize
    # type a bare dir name to cd into it
    shopt -s autocd 2>/dev/null
    # autocorrect minor typos in cd paths
    shopt -s cdspell 2>/dev/null
    shopt -s dirspell 2>/dev/null
    # ** matches recursively
    shopt -s globstar 2>/dev/null
    # case-insensitive globbing
    shopt -s nocaseglob

    # Big, de-duplicated, shared-across-sessions history (fish remembers everything)
    export HISTSIZE=100000
    export HISTFILESIZE=200000
    export HISTCONTROL=ignoreboth:erasedups
    export HISTIGNORE='ls:ll:l:c:e:cd:pwd:clear:history:exit'
    export HISTTIMEFORMAT='%F %T '
    # flush each command to history immediately (so new shells see it).
    # Idempotent + no empty command, so it composes safely with the
    # PROMPT_COMMAND that direnv/zoxide/starship also append to.
    case ";${PROMPT_COMMAND};" in
        *";history -a;"*) ;;
        *) PROMPT_COMMAND="history -a${PROMPT_COMMAND:+;${PROMPT_COMMAND}}" ;;
    esac
    ;;
esac

# ---------------------------------------------------------------------------
# Aliases (translated from fish abbreviations)
# ---------------------------------------------------------------------------
alias cat='bat'
alias c='clear'
alias e='exit'
alias venv='source .venv/bin/activate'
alias tls='tmux ls'

if command -v eza >/dev/null 2>&1; then
    # icons + colored output + dirs first + git status column
    _EZA='eza --icons=auto --color=auto --group-directories-first'
    alias l="$_EZA"
    alias ls="$_EZA"
    alias ll="$_EZA -l --git --header"
    alias lll="$_EZA -la --git --header"
    alias lt="$_EZA --tree --level=2"          # tree view, 2 levels deep
    unset _EZA
else
    alias l='ls -G'
    alias ls='ls -G'
    alias ll='ls -lhG'
    alias lll='ls -lahG'
fi

# Colored folders/files everywhere (ls fallback + completion menu coloring)
export CLICOLOR=1
export LSCOLORS='ExGxFxdaCxDaDahbadeche'   # BSD ls colors (cyan dirs, etc.)

alias tree="tree -a -I '.git' --prune"

# Git
alias gs='git status'
alias gp='git push'
alias 'gp!'='git push --force-with-lease'
alias ga='git add'
alias gaa='git add --all'
alias grm='git rm'
alias gpu='git push -u origin $(git rev-parse --abbrev-ref HEAD)'
alias gbd='git branch -d'
alias gbdf='git branch -d $(git branch --sort=-committerdate | fzf | sed -e "s/[\*[:space:]]//g" | xargs)'
alias gbDf='git branch -D $(git branch --sort=-committerdate | fzf | sed -e "s/[\*[:space:]]//g" | xargs)'
alias gbD='git branch -D'
alias gbda='git branch --merged | egrep -v "(^\*|master|main|dev)"'
alias gswf='git switch $(git branch --sort=-committerdate | fzf | sed -e "s/[\*[:space:]]//g" | xargs)'
alias gsw='git switch'
alias gswc='git switch -c'
alias gcm='git commit -m'
alias gcam='git commit -am'
alias gac='git add --all && git commit -m'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git pull'
alias grb='git rebase'
alias grbc='git rebase --continue'
alias grba='git rebase --abort'
alias grbi='git rebase -i'
alias gf='git fetch'
alias gsur='git submodule update --recursive'
alias gcount='git rev-list --count HEAD && git ls-files | xargs wc -l'
alias glog='git log --oneline --decorate --all --graph'
alias gme='git shortlog -sn'

# Docker
alias dps='docker ps'
alias ds='docker stop'
alias dpa='docker system prune -a -f --volumes'

# Rust
alias cr='cargo run'
alias ct='cargo test'
alias cb='cargo build'
alias cc='cargo check'
alias cclip='cargo clippy'
alias cfmt='cargo fmt'

# Go
alias gr='go run'
alias gt='go test'
alias gb='go build'
alias gc='go clean'
alias gmod='go mod'

# Python
alias ve='source env/bin/activate'
alias dve='deactivate'
alias pipr='uv pip install -r requirements.txt'
alias pipf='uv pip freeze > requirements.txt'
alias pyst='uv init && uv venv && source .venv/bin/activate'

# ---------------------------------------------------------------------------
# Functions (translated from fish functions)
# ---------------------------------------------------------------------------
v() {
    if [ -z "$1" ]; then nvim .; else nvim "$1"; fi
}

# mkdir + cd into the created directory
mkdir() {
    command mkdir "$@" || return
    local last
    for last in "$@"; do :; done
    case "$last" in
        -*) ;;
        *) cd "$last";;
    esac
}

# ---------------------------------------------------------------------------
# Tool initialization
# ---------------------------------------------------------------------------
# bash-completion@2  — THE tab-completion engine (git/docker/etc. subcommands).
# Must be sourced before other completion scripts.
if [ -r /opt/homebrew/etc/profile.d/bash_completion.sh ]; then
    # Lazy: bash-completion loads ~/.local/share/bash-completion/completions/<cmd> on first <Tab>.
    # Those are symlinks to brew's etc/bash_completion.d (refreshed by mac-sweep --weekly); the
    # empty compat dir stops it sourcing all 117 files at startup (~1 s, 2026-12-08).
    export BASH_COMPLETION_COMPAT_DIR="$HOME/.local/share/bash-completion/compat"
    . /opt/homebrew/etc/profile.d/bash_completion.sh
fi

# fzf — fuzzy finder + keybindings (Ctrl-R history, Ctrl-T files, Alt-C cd)
if command -v fzf >/dev/null 2>&1; then
    eval "$(fzf --bash)"
    export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --info=inline'
    command -v fd >/dev/null 2>&1 && export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# zoxide — smarter cd. `z foo` jumps to best match, `zi` for interactive pick.
if command -v zoxide >/dev/null 2>&1; then
    if [[ $- == *i* && -t 1 ]]; then eval "$(zoxide init bash --cmd cd)"; else eval "$(zoxide init bash)"; fi
fi

# direnv
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook bash)"

# Google Cloud SDK
[ -f "$HOME/google-cloud-sdk/path.bash.inc" ]       && . "$HOME/google-cloud-sdk/path.bash.inc"
[ -f "$HOME/google-cloud-sdk/completion.bash.inc" ] && . "$HOME/google-cloud-sdk/completion.bash.inc"

# iTerm2 shell integration (if installed)
[ -f "$HOME/.iterm2_shell_integration.bash" ] && source "$HOME/.iterm2_shell_integration.bash"


# Starship prompt (after conda so it wraps the final prompt)
# Only init in a real interactive, non-dumb terminal. Non-interactive shells
# (and TERM=dumb sessions like editors / CI / agent-spawned shells) don't draw
# a prompt, and letting starship install its PROMPT_COMMAND there makes it log
# "(starship::print): Under a 'dumb' terminal (TERM=dumb)." on every command.
if [[ $- == *i* && "$TERM" != "dumb" && -n "$TERM" ]] && command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi


# Personal / machine-only settings (keys, client profiles, private aliases): never in this repo.
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"

# ble.sh — attach the line editor now that the prompt/tools are configured.
# Must be the LAST thing in this file.
[[ ! ${BLE_VERSION-} ]] || ble-attach






[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"

command -v atuin >/dev/null && eval "$(atuin init bash)"

export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/rc"
_prepend_path "$HOME/.elan/bin"   # lean / lake
_prepend_path "$HOME/.local/bin"  # keep user bins first after installers above
export PATH

# mise: per-repo tool versions (.nvmrc, .node-version, .tool-versions, mise.toml); brew node is the
export MISE_TRUSTED_CONFIG_PATHS="$HOME/.claude/dotfiles:$HOME/.config/mise"  # its config is a symlink into this repo
# global fallback. Real terminals get the prompt hook, agent shells get shims (no hook cost).
if [[ $- == *i* && -t 1 ]] && command -v mise >/dev/null; then eval "$(mise activate bash)"; else _prepend_path "$HOME/.local/share/mise/shims"; export PATH; fi
