# Port of the interactive parts of shell/alias - loaded only in interactive shells
if status is-interactive
    # FZF helpers
    alias ff="fzf --preview 'bat --style=numbers --color=always {}'"

    # useful programs
    alias gpt='tgpt -i'
    alias cht='cht.sh --shell'

    # editors & misc
    alias vi='nvim -u NONE'
    alias hx=helix
    alias V=sudoedit
    alias rtop='radeontop -c'

    # DEV
    alias cargo-t='cargo test -- --nocapture'
    alias cr='cargo run'
    alias cre='cargo run --example'
    alias crr='cargo run --release'
    alias pypy='pypy3'
    alias pt='ptpython3 --vi'
    alias uv-py="uv run python"
    alias act='source .venv/bin/activate'

    # short cd helpers
    alias doc="cd ~/Documents/"
    alias dow="cd ~/Downloads/"

    # edit config / window menu
    alias e="bash ~/scripts/edit_config.sh"
    alias h="bash ~/scripts/window_menu.sh"

    # MISC
    alias wget_website='wget --recursive --no-clobber --page-requisites --html-extension --convert-links --restrict-file-names=windows --domains website.org --no-parent '

    alias cli="xsel -ib"
    alias clo="xsel -ob"

    # DOTNET
    alias dotnet-sln-add='find . -name "*.csproj" -exec dotnet sln add {} +'

    alias claudex="claude --dangerously-skip-permissions"
end
