# All shell aliases in one place - loaded only in interactive shells
if status is-interactive
    # System & Core
    alias ls='eza'
    alias l='ls -l'
    alias la='ls -a'
    alias lx='ls -lbhHigUmuSa@'
    alias lah='ls -lah'
    alias tree='eza -l --tree --level=2 --git-ignore --long --icons --git'
    alias grep='grep --color=auto'
    alias diff='diff --color'
    alias ip='ip --color=auto'

    alias cp="cp -iv"
    alias mv="mv -iv"
    alias rm="rm -iv"

    # Editors & misc
    alias b=btop
    alias v=nvim
    alias vi='nvim -u NONE'
    alias hx=helix
    alias V=sudoedit
    alias t='tmux new-session -A -s main'

    # Package Manager Shortcuts (Paru / Pacman)
    alias ss='paru -Ss'
    alias s='paru -S'
    alias syu='paru -Syu'

    # Git
    alias gst='git status'
    alias glt='git log --oneline --decorate --graph'
    alias glta='git log --graph --pretty=\'%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset\' --all'

    # X11 clipboard
    alias copy="xsel -ib"
    alias paste="xsel -ob"

    # edit config / window menu
    alias e="bash ~/scripts/edit_config.sh"
end
