function fman --description "pick a man page with fzf and open it"
    man -k . | fzf --prompt='Man> ' \
                   --preview="echo {} | grep -o '^[^(]*' | xargs man" \
                   --bind "enter:execute(echo {} | grep -o '^[^(]*' | xargs man)"
end
