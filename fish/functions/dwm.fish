function dwm --description 'Start the dwm session (Xephyr + dwm + ghostty), detached from this terminal'
    set -l state ~/.local/state/dwm-session
    mkdir -p $state

    if xdpyinfo -display :80 >/dev/null 2>&1
        if pgrep -x dwm >/dev/null 2>&1
            echo "dwm: already running on :80"
            return 0
        end
        # A dead session's nested server is still being torn down; let it go.
        for i in (seq 1 30)
            xdpyinfo -display :80 >/dev/null 2>&1; or break
            sleep 0.1
        end
    end

    # dwm-launch runs the session under setsid, so closing this terminal
    # (SIGHUP) cannot take dwm or Xephyr down with it.
    if /home/user/.local/bin/dwm-launch
        echo "dwm: started on :80 (detached; close this terminal freely)"
        return 0
    end

    echo "dwm: failed to start - see $state/invocations.log and $state/xephyr.log" >&2
    return 1
end
