# Log package operations to ~/.package_operation_log.txt (port of shell/alias wrapper)
function __wrap_and_log --description "log a package-manager invocation, then run it"
    set -l cmd $argv[1]
    set -e argv[1]
    set -l timestamp (date +"%Y-%m-%d %H:%M:%S")
    echo "$timestamp: $cmd $argv" >> ~/.package_operation_log.txt
    command $cmd $argv
    set -l exit_code $status
    echo "$timestamp: $cmd finished with exit code $exit_code" >> ~/.package_operation_log.txt
    return $exit_code
end

if status is-interactive
    function apt --wraps apt
        __wrap_and_log apt $argv
    end

    function apt-get --wraps apt-get
        __wrap_and_log apt-get $argv
    end
end
