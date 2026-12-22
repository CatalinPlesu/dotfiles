# Extract an archive into the current directory, archive removed on success (pair of archive)
function unarchive --description "extract an archive and remove it on success"
    set -l f $argv[1]
    switch "$f"
        case '*.tar.zst' '*.tzst'
            tar -I 'zstd -d --long=31' -xf "$f"
        case '*.tar.gz' '*.tgz'
            tar -xzf "$f"
        case '*.tar.xz' '*.txz'
            tar -xJf "$f"
        case '*.tar.bz2' '*.tbz2' '*.tbz'
            tar -xjf "$f"
        case '*.tar'
            tar -xf "$f"
        case '*.zst'
            zstd -d --long=31 "$f"
        case '*.zip'
            unzip "$f"
        case '*.7z' '*.rar'
            7z x "$f"
        case '*'
            echo "unarchive: don't know how to extract $f" >&2
            return 1
    end
    and rm -- "$f"
end
