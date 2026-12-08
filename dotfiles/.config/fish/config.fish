fish_add_path ~/.local/bin
fish_add_path /usr/local/bin
source "$HOME/.cargo/env.fish"
fish_add_path /Users/arkashjain/miniforge3/
fish_add_path /opt/homebrew/bin
fish_add_path /Users/arkashjain/apache-maven-3.9.6/bin
fish_add_path /Library/Java/JavaVirtualMachines/jdk-11.0.12.jdk/Contents/Home/bin
fish_add_path /Library/Java

abbr -a cat 'bat'
abbr -a c clear
abbr -a e exit
abbr -a dot 'cd ~/Documents/dotfiles/'
abbr -a personal 'cd ~/personal/'
abbr -a venv 'source .venv/bin/activate.fish'
abbr -a tls 'tmux ls'

#abbr -a ls 'eza --color=always --long --git --icons=always --no-time --no-user --no-permissions --color-scale-mode=fixed'

if command -v exa > /dev/null
    abbr -a l 'exa'
    abbr -a ls 'eza ' 
    abbr -a ll 'exa -l'
    abbr -a lll 'exa -la'
else
    abbr -a l 'ls'
    abbr -a ll 'ls -l'
    abbr -a lll 'ls -la'
end

function v
    if test -z $argv[1]
        nvim .
    else
        nvim $argv[1]
    end
end


abbr -a tree "tree -a -I '.git' --prune"
# h = 22
abbr -a rectangle_height "defaults write com.knollsoft.Rectangle screenEdgeGapTop -int "

# Git aliases
abbr -a gs 'git status'
abbr -a gp 'git push'
abbr -a gp! 'git push --force-with-lease'
abbr -a ga 'git add'
abbr -a gaa 'git add --all'
abbr -a grm 'git rm'
abbr -a gpu 'git push -u origin $(git rev-parse --abbrev-ref HEAD)'
abbr -a gbd 'git branch -d'
abbr -a gbdf 'git branch -d (git branch --sort=-committerdate | fzf | sed -e "s/[\*[:space:]]//g" | xargs)'
abbr -a gbDf 'git branch -D (git branch --sort=-committerdate | fzf | sed -e "s/[\*[:space:]]//g" | xargs)'
abbr -a gbD 'git branch -D'
abbr -a gbda 'git branch --merged | egrep -v "(^\*|master|main|dev)'
abbr -a gswf 'git switch (git branch --sort=-committerdate | fzf | sed -e "s/[\*[:space:]]//g" | xargs)'
abbr -a gsw 'git switch'
abbr -a gswc 'git switch -c'
abbr -a --set-cursor=% gcm 'git commit -m "%"'
abbr -a --set-cursor=% gcam 'git commit -am "%"'
abbr -a --set-cursor=% gac 'git add --all && git commit -m "%"'
abbr -a gd 'git diff'
abbr -a gds 'git diff --staged'
abbr -a gl 'git pull'
abbr -a grb 'git rebase'
abbr -a grbc 'git rebase --continue'
abbr -a grba 'git rebase --abort'
abbr -a grbi 'git rebase -i'
abbr -a gf 'git fetch'
abbr -a gsur 'git submodule update --recursive'
abbr -a gcount 'git rev-list --count HEAD && git ls-files | xargs wc -l'
abbr -a glog 'git log --oneline --decorate --all --graph'
abbr -a gme 'git shortlog -sn'
#abbr -a java11 'export JAVA_HOME=`/usr/libexec/java_home -v 11.0.21`'

# # Tmux aliases
# abbr -a t 'tmux'
# abbr -a ta 'tmux attach'
# abbr -a tks 'tmux kill-session'
# abbr -a tksa 'tmux kill-session -a'
# abbr -a tmls 'tmux ls'

# Docker aliases
abbr -a dps 'docker ps'
abbr -a ds 'docker stop'
abbr -a dpa 'docker system prune -a -f --volumes'

# Rust aliases
abbr -a cr 'cargo run'
abbr -a ct 'cargo test'
abbr -a cb 'cargo build'
abbr -a cc 'cargo check'
abbr -a cclip 'cargo clippy'
abbr -a cfmt 'cargo fmt'

# Go aliases
abbr -a gr 'go run'
abbr -a gt 'go test'
abbr -a gb 'go build'
abbr -a gc 'go clean'
abbr -a gmod 'go mod'

# Python aliases
abbr -a ve "source env/bin/activate.fish"
abbr -a dve "deactivate"
abbr -a pipr "pip install -r requirements.txt"
abbr -a pipf "pip freeze > requirements.txt"
abbr -a pyst "touch .gitignore && touch requirements.txt && touch README.md && python3 -m venv env && source env/bin/activate.fish" 


function mkdir -d "Create a directory and set CWD"
    command mkdir $argv
    if test $status = 0
        switch $argv[(count $argv)]
            case '-*'

            case '*'
                cd $argv[(count $argv)]
                return
        end
    end
end

function notify
    set -l job (jobs -l -g)
    or begin; echo "There are no jobs" >&2; return 1; end

    function _notify_job_$job --on-job-exit $job --inherit-variable job
        echo -n \a # beep
        functions -e _notify_job_$job
    end
end



# # tmux sessionizer
# bind \cf tmux-sessionizer
# setenv FZF_DEFAULT_OPTS "--border --color 'pointer:#B3E1A7,bg+:-1,fg+:#B3E1A7'"

# Editor
set -x EDITOR nvim
set -x GIT_EDITOR $EDITOR

# colored man output
# from http://linuxtidbits.wordpress.com/2009/03/23/less-colors-for-man-pages/
setenv LESS_TERMCAP_mb \e'[01;31m'      
# begin blinking
setenv LESS_TERMCAP_md \e'[01;38;5;74m'  
# begin bold
setenv LESS_TERMCAP_me \e'[0m'          
# end mode
setenv LESS_TERMCAP_se \e'[0m'           
# end standout-mode
setenv LESS_TERMCAP_so \e'[38;5;246m'    
# begin standout-mode - info box
setenv LESS_TERMCAP_ue \e'[0m'           
# end underline
setenv LESS_TERMCAP_us \e'[04;38;5;146m'
# begin underline

set -Ux STARSHIP_LOG 'error'
starship init fish | source

function fish_greeting
    echo
    neofetch
end

test -e {$HOME}/.iterm2_shell_integration.fish ; and source {$HOME}/.iterm2_shell_integration.fish


# >>> coursier install directory >>>
set -gx PATH "$PATH:/Users/arkashjain/Library/Application Support/Coursier/bin"
# <<< coursier install directory <<<
#


set -gx PATH "$HOME/miniforge3/bin:$PATH"
set -gx PATH "$PATH:/Users/arkashjain/.local/bin"
set -gx PATH "$PATH:/usr/local/bin"
set -gx PATH "$PATH:/opt/homebrew/bin"

# adding maven to path
set -gx PATH "$PATH:/Users/arkashjain/apache-maven-3.9.6/bin"
set -gx ANTHROPIC_API_KEY (security find-generic-password -a arkashjain -s ANTHROPIC_API_KEY -w 2>/dev/null)

# Java 21 — required by Maestro (needs JDK 17+)
set --export JAVA_HOME (/usr/libexec/java_home -v 21)
set -gx PATH "$PATH:$JAVA_HOME/bin"


direnv hook fish | source

set --export FLINK_HOME /Users/arkashjain/flink-1.18.1
# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/arkashjain/google-cloud-sdk/path.fish.inc' ]; . '/Users/arkashjain/google-cloud-sdk/path.fish.inc'; end


# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
if test -f /Users/arkashjain/miniforge3/bin/conda
    eval /Users/arkashjain/miniforge3/bin/conda "shell.fish" "hook" $argv | source
else
    if test -f "/Users/arkashjain/miniforge3/etc/fish/conf.d/conda.fish"
        . "/Users/arkashjain/miniforge3/etc/fish/conf.d/conda.fish"
    else
        set -x PATH "/Users/arkashjain/miniforge3/bin" $PATH
    end
end
# <<< conda initialize <<<



# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

# >>> grok installer >>>
fish_add_path $HOME/.grok/bin
# <<< grok installer <<<


# Added by Antigravity CLI installer
set -gx PATH "/Users/arkashjain/.local/bin" $PATH

if status is-interactive
    atuin init fish | source
end
