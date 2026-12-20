# cd to a directory under the current git repo root picked with fzf (port of shell/alias zd)
function zd --description "cd to a directory under the git repo root picked with fzf"
    set -l root (git rev-parse --show-toplevel 2>/dev/null; or echo .)
    set -l fd fd
    command -q fd; or set fd fdfind
    echo -e "$root\n"($fd --type d --max-depth 4 . $root) | fzf | read -l dir
    and cd $dir
end
