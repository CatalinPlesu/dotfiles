function _expand_home --description 'Expand leading "home" path component to ~'
    string replace -r '^home(?=/|$)' '~' -- $argv[1]
end
