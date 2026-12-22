# <name>.7z from a file or directory, original removed on success (pair of unarchive)
function archive --description "compress into <name>.7z and remove the original [level 0-9]"
    set -l src (string trim --right --chars=/ -- "$argv[1]")
    set -l level 7
    if set -q argv[2]
        set level $argv[2]
    end
    set -l out (path resolve -- "$src").7z
    if test -e "$out"
        echo "archive: $out exists" >&2
        return 1
    end
    pushd (path dirname -- "$src")
    or return 1
    7z a -t7z -m0=lzma2 -mx=$level -mmt=on -ms=on -- "$out" (path basename -- "$src")
    set -l st $status
    popd
    if test $st -ne 0
        rm -f -- "$out"
        echo "archive: failed, original kept: $src" >&2
        return 1
    end
    rm -rf -- "$src"
end
