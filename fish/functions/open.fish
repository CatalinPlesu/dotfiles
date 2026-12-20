function open --description "open files/urls in the default application"
    xdg-open $argv >/dev/null 2>&1 &
end
