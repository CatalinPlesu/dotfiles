function zed --description "Open files/directories in Zed (Flatpak)"
    # Resolve existing paths to absolute so they open correctly from the sandbox
    set -l args
    for arg in $argv
        if test -e "$arg"
            set -a args (realpath -- "$arg")
        else
            set -a args "$arg"
        end
    end
    flatpak run dev.zed.Zed $args
end
