if status is-interactive
    # -------------------------------------------------------------------------
    # 1. Environment Variables
    # -------------------------------------------------------------------------
    set -gx EDITOR nvim
    set -gx TERMINAL ghostty
    set -gx BROWSER qutebrowser
    set -gx SUDO_EDITOR nvim

    # -------------------------------------------------------------------------
    # 2. PATH Additions
    # -------------------------------------------------------------------------
    fish_add_path ~/scripts
    fish_add_path ~/.atuin/bin
    fish_add_path ~/.local/bin
    fish_add_path ~/.nix-profile/bin
    fish_add_path ~/.dotnet/tools
    fish_add_path ~/.local/share/npm-global/bin
    fish_add_path "$(go env GOPATH)/bin"
    fish_add_path ~/.bun/bin
    fish_add_path ~/.pulumi/bin
    fish_add_path ~/w/exp/xp/bin
    fish_add_path ~/w/dev/monarch/bin
    fish_add_path ~/.opencode/bin
    fish_add_path ~/.local/share/go/bin
    fish_add_path ~/dev/flutter/bin
    fish_add_path ~/.pub-cache/bin

    # XDG-style extras (port of shell/env)
    set -gx LESSHISTFILE -
    set -gx TMUX_TMPDIR $XDG_RUNTIME_DIR
    set -gx CARGO_HOME "$XDG_DATA_HOME/cargo"
    set -gx GOPATH "$XDG_DATA_HOME/go"
    set -gx NODE_REPL_HISTORY "$XDG_DATA_HOME/node_repl_history"
    set -gx NPM_CONFIG_USERCONFIG "$XDG_CONFIG_HOME/npm/npmrc"

    function update_path_cwd --on-variable PWD
        if set -q PWD_PREV
            set -g PATH (string match -v -e "$PWD_PREV" $PATH)
        end
        set -g PATH $PATH $PWD
        set -g PWD_PREV $PWD
    end
    # -------------------------------------------------------------------------
    # 3. Vi Mode & Bindings
    # -------------------------------------------------------------------------
    fish_vi_key_bindings

    bind -M default y fish_clipboard_copy
    bind -M default p fish_clipboard_paste
    bind -M insert \cy accept-autosuggestion
    bind -M default \cy accept-autosuggestion
    bind -M insert \cv edit_command_buffer
    bind -M default \cv edit_command_buffer

    # FZF / Utility Shortcuts
    bind -M insert \cf 'cd (dirname (fzf)); commandline -f repaint'
    bind -M insert \ce 'nvim (fzf); commandline -f repaint'
    bind -M insert \cz 'cd (cat ~/.z | cut -d "|" -f 1 | fzf); commandline -f repaint'
    bind -M insert \ct 'nautilus . >/dev/null 2>&1 &; commandline -f repaint'

    # -------------------------------------------------------------------------
    # 4. Aliases
    # -------------------------------------------------------------------------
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

    # Terminal & Editors
    alias b=btop
    alias v=nvim
    alias t='tmux new-session -A -s main'

    # Package Manager Shortcuts (Paru / Pacman)
    alias ss='paru -Ss'
    alias s='paru -S'
    alias syu='paru -Syu'

    # Git
    alias gst='git status'
    alias glt='git log --oneline --decorate --graph'
    alias glta='git log --graph --pretty=\'%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset\' --all'

    # -------------------------------------------------------------------------
    # 5. Tool Integrations
    # -------------------------------------------------------------------------
    type -q atuin; and atuin init fish | source
    type -q starship; and starship init fish | source
    type -q mise; and mise activate fish | source
    type -q zoxide; and zoxide init fish | source
end

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH
set -gx PULUMI_CONFIG_PASSPHRASE_FILE $HOME/.config/pulumi/passphrase
mise activate fish | source

# Qwen Code PATH block begin
contains ~/.local/bin $PATH; or set -gx PATH ~/.local/bin $PATH
# Qwen Code PATH block end
set -gx COLORTERM truecolor
