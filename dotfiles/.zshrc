### Aliases
alias vim='nvim'
# Git
alias gaa='git add --all'
alias gcm='git commit -m'
alias gca='git add --all && git commit -m'
alias gpl='git pull'
alias gp='git push'
alias gsw='git switch'
alias gswc='git switch -c'

# Docker
alias dps='docker ps'
alias dpa='docker system prune --volumes'
alias ds='docker stop'
alias drm='docker rm'

# General
alias now='date +"%T"'
alias nowdate='date +"%d-%m-%Y"'
alias f='fd'
alias claued='claude' clayde='claude' cluade='claude'

# Rust
alias cr='cargo run'
alias ct='cargo test'
alias cb='cargo build'
alias cc='cargo check'
alias cclip='cargo clippy'
alias cfmt='cargo fmt'
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# mise replaces nvm (2026-12-08): per-repo node from .nvmrc/.node-version/.tool-versions.
export MISE_TRUSTED_CONFIG_PATHS="$HOME/.claude/dotfiles:$HOME/.config/mise"  # its config is a symlink into this repo
command -v mise >/dev/null && eval "$(mise activate zsh)"
export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

command -v starship >/dev/null && eval "$(starship init zsh)"


export PATH="$HOME/.local/bin:$PATH"


# Anchor/Spot AWS: permanent IAM key profile (added 2026-08-24).
# scripts/aws-anchor.sh and deploy/aws/*.sh read this; it defaults to the 1h-SSO Arkash_spot otherwise.
export ANCHOR_AWS_PROFILE=spot-perm



[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"

command -v atuin >/dev/null && eval "$(atuin init zsh)"

# zoxide: 'cd proj' jumps to the most-used dir matching 'proj'; plain paths work as before.
command -v zoxide >/dev/null && eval "$(zoxide init zsh --cmd cd)"

path=($HOME/.elan/bin $path)  # lean/lake via elan
typeset -U path  # drop duplicate PATH entries

export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/rc"
