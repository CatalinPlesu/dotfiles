# Port of the interactive parts of shell/alias - loaded only in interactive shells
if status is-interactive
    # editors & misc
    alias vi='nvim -u NONE'
    alias hx=helix
    alias V=sudoedit

    # edit config / window menu
    alias e="bash ~/scripts/edit_config.sh"

    alias copy="xsel -ib"
    alias paste="xsel -ob"
end
