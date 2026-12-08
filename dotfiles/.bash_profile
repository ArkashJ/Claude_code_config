# ~/.bash_profile — login shells source the full interactive config in ~/.bashrc.
# (conda init, cargo env, maestro PATH, etc. all live in ~/.bashrc now.)
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"

# >>> Codex installer >>>
export PATH="/Users/arkashjain/.local/bin:$PATH"
# <<< Codex installer <<<

[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"
