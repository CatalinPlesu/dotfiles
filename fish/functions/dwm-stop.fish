function dwm-stop --description 'Stop the dwm session (dwm takes Xephyr down with it)'
    set -l state ~/.local/state/dwm-session
    set -l pids (pgrep -x dwm)

    if test -z "$pids"
        # dwm may not be running but a stray nested server might be
        set -l x (pgrep -x Xephyr)
        if test -n "$x"
            kill $x 2>/dev/null
            echo "dwm: no dwm running, stopped leftover Xephyr"
            return 0
        end
        echo "dwm: not running"
        return 0
    end

    kill $pids

    # Wait until the supervisor is really gone (display down and its flock
    # released), otherwise an immediate `dwm` races the teardown.
    for i in (seq 1 100)
        if not xdpyinfo -display :80 >/dev/null 2>&1
            if flock -n $state/lock true 2>/dev/null
                echo "dwm: stopped"
                return 0
            end
        end
        sleep 0.1
    end

    echo "dwm: still running (pids: $pids)" >&2
    return 1
end
