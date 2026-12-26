# -------------------------------------------------------------------------
# 0. Machine-specific config
#    Sourced only when fish/hosts/<hostname>.fish exists
# -------------------------------------------------------------------------
set -l _host_config (status dirname)/hosts/$hostname.fish
if test -f "$_host_config"
    source "$_host_config"
end

# Nix (added by Nix installer) - inlined from conf.d/nix.fish
if test -e ~/.nix-profile/etc/profile.d/nix.fish
    source ~/.nix-profile/etc/profile.d/nix.fish
end

if status is-interactive
    # -------------------------------------------------------------------------
    # 1. Environment Variables
    # -------------------------------------------------------------------------
    set -gx EDITOR nvim
    set -gx TERMINAL kitty
    set -gx BROWSER waterfox
    set -gx SUDO_EDITOR nvim

    # -------------------------------------------------------------------------
    # 2. PATH Additions (portable; machine-specific paths live in hosts/)
    # -------------------------------------------------------------------------
    fish_add_path ~/.local/bin
    fish_add_path ~/.opencode/bin

    # XDG-style extras (port of shell/env)
    set -gx LESSHISTFILE -
    set -gx TMUX_TMPDIR $XDG_RUNTIME_DIR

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

    # Expand abbreviations on Tab before completing (so home/D<TAB> -> ~/Downloads)
    # Bound in both modes: insert (vi) and default (emacs/portable)
    bind \t 'commandline -f expand-abbr complete'
    bind -M insert \t 'commandline -f expand-abbr complete'

    # FZF / Utility Shortcuts
    bind -M insert \cf 'cd (dirname (fzf)); commandline -f repaint'
    bind -M insert \ce 'nvim (fzf); commandline -f repaint'
    bind -M insert \cz 'cd (cat ~/.z | cut -d "|" -f 1 | fzf); commandline -f repaint'
    bind -M insert \ct 'dolphin . >/dev/null 2>&1 &; commandline -f repaint'

    # -------------------------------------------------------------------------
    # 4. Tool Integrations
    # -------------------------------------------------------------------------
    # (aliases live in conf.d/alias.fish)
    type -q atuin; and atuin init fish | source
    type -q starship; and starship init fish | source
    type -q mise; and mise activate fish | source
    type -q zoxide; and zoxide init fish | source

    # kubectl: generate fish completions once (alias k wraps kubectl)
    if type -q kubectl; and not test -f ~/.config/fish/completions/kubectl.fish
        mkdir -p ~/.config/fish/completions
        kubectl completion fish >~/.config/fish/completions/kubectl.fish
    end

    # -------------------------------------------------------------------------
    # 5. Abbreviations
    # -------------------------------------------------------------------------
    # Plain abbrs only expand on Space/Enter, so "home/Downloads" needs a
    # regex abbr + function (see functions/_expand_home.fish).
    abbr -a home_path --position anywhere --regex '^home(/.*)?$' --function _expand_home
end

# Qwen Code PATH block begin
contains ~/.local/bin $PATH; or set -gx PATH ~/.local/bin $PATH
# Qwen Code PATH block end
set -gx COLORTERM truecolor
