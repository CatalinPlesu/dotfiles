# cd to a directory under $HOME picked with fzf (port of shell/alias zh)
function zh --description "cd to a directory under \$HOME picked with fzf"
    set -l fd fd
    command -q fd; or set fd fdfind
    echo -e "~\n"($fd --type d --max-depth 4 . ~) | fzf | read -l dir
    and cd $dir
end
