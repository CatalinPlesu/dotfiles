# cplesu-nb (WSL) specific config
# Sourced by fish/config.fish only when hostname = cplesu-nb
# Moved here from config.fish so master stays portable across hosts.

# -------------------------------------------------------------------------
# Machine-specific PATH additions
# -------------------------------------------------------------------------
fish_add_path ~/.dotnet/tools

# paths kept from the old local config (dirs may not exist on every clone)
fish_add_path ~/scripts
fish_add_path ~/.atuin/bin
fish_add_path ~/.local/share/npm-global/bin
fish_add_path "$(go env GOPATH)/bin"
fish_add_path ~/.bun/bin
fish_add_path ~/.pulumi/bin
fish_add_path ~/w/exp/xp/bin
fish_add_path ~/w/dev/monarch/bin
fish_add_path ~/.local/share/go/bin
fish_add_path ~/dev/flutter/bin
fish_add_path ~/.pub-cache/bin

# -------------------------------------------------------------------------
# language toolchains (cargo / go / node) - guarded, they may be absent
# -------------------------------------------------------------------------
if test -n "$XDG_DATA_HOME"
    if command -sq cargo
        set -gx CARGO_HOME "$XDG_DATA_HOME/cargo"
    end
    if command -sq go
        set -gx GOPATH "$XDG_DATA_HOME/go"
    end
    if command -sq node
        set -gx NODE_REPL_HISTORY "$XDG_DATA_HOME/node_repl_history"
    end
end
if command -sq npm
    set -gx NPM_CONFIG_USERCONFIG "$HOME/.config/npm/npmrc"
end

# -------------------------------------------------------------------------
# bun / pulumi / mise
# -------------------------------------------------------------------------
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

if test -e ~/.config/pulumi/passphrase
    set -gx PULUMI_CONFIG_PASSPHRASE_FILE $HOME/.config/pulumi/passphrase
end

if command -sq mise
    mise activate fish | source
end
