# CKAD DOJO / CK-X helpers for fish (port of ~/.dojo-ckx.sh)
# Autoloaded via conf.d - mirrors bash/zsh dojo(), ckx(), musashi(), kstatus()

function _ensure_minikube --description "ensure minikube with 6G docker driver"
    if not docker info >/dev/null 2>&1
        echo "🐳 docker daemon not responding, trying to start..."
        echo "password" | sudo -S systemctl start docker 2>&1 | tail -5
        sleep 2
        if not docker info >/dev/null 2>&1
            echo "⚠️  docker still not reachable as user (group membership needs relogin). Trying sudo..."
            if sudo docker info >/dev/null 2>&1
                echo "⚠️  Fixing docker.sock perms for current session..."
                echo "password" | sudo -S chmod 666 /var/run/docker.sock 2>/dev/null; or true
            end
        end
    end

    if minikube status 2>&1 | grep -q "Running"
        echo "✅ minikube already running"
        kubectl cluster-info 2>/dev/null | head -n 3; or true
        kubectl config use-context minikube >/dev/null 2>&1; or true
        return 0
    end

    echo "⛵ minikube not running -> starting with 6GB (docker driver)..."
    echo "   this may take 2-4 minutes on first run (pulling images)..."
    if not minikube start --driver=docker --memory=6144 --cpus=4 --disk-size=20g --kubernetes-version=stable 2>&1
        echo "⚠️  retry with 2 CPUs..."
        minikube start --driver=docker --memory=6144 --cpus=2 --disk-size=20g
    end
    echo "✅ minikube started"
    kubectl cluster-info 2>&1 | head -n 5; or true
    kubectl config use-context minikube >/dev/null 2>&1; or true
end

function _uv_bin --description "resolve the uv binary (PATH, then ~/.local/bin)"
    if command -q uv
        command -s uv
    else if test -x "$HOME/.local/bin/uv"
        echo "$HOME/.local/bin/uv"
    end
end

function dojo --description "ckad-dojo launcher (port of bash dojo())"
    _ensure_minikube
    if test ! -d "$HOME/ckad-dojo"
        echo "📥 cloning ckad-dojo..."
        git clone https://github.com/TiPunchLabs/ckad-dojo.git "$HOME/ckad-dojo"
    end
    cd "$HOME/ckad-dojo"; or return 1
    set -l uv (_uv_bin)
    if test -z "$uv"
        echo "❌ uv not found (looked in PATH and ~/.local/bin)."
        echo "   install: curl -LsSf https://astral.sh/uv/install.sh | sh"
        return 1
    end
    if test (count $argv) -eq 0
        echo "🚀 launching ckad-dojo (interactive menu)..."
        echo "   Tip: use 'dojo --help' to see options, or pass a dojo name e.g. 'dojo ckad-simulation1'"
        $uv run ckad-dojo
    else
        $uv run ckad-dojo $argv
    end
end

function ckad --wraps dojo --description "alias for dojo"
    dojo $argv
end

function ckad-dojo --wraps dojo --description "alias for dojo"
    dojo $argv
end

function ckx-upstream --description "upstream CK-X launcher (~/CK-X)"
    set -l sub ""
    if test (count $argv) -ge 1
        set sub $argv[1]
    end
    switch "$sub"
        case down stop restart logs ps pull config up
            if test ! -d "$HOME/CK-X"
                echo "CK-X not found at ~/CK-X"
                return 1
            end
            cd "$HOME/CK-X"; or return 1
            echo "▶️  ckx $argv -> docker compose $argv"
            docker compose $argv 2>&1
            return $status
        case --help -h help
            echo "Usage: ckx [up|down|stop|restart|logs|ps|pull|config|--pull]"
            echo "  ckx         # start (up -d, fast, no pull)"
            echo "  ckx --pull  # pull images then up"
            echo "  ckx down    # stop & remove CK-X stack"
            echo "  ckx stop    # stop only"
            echo "  ckx logs [-f] / ckx ps / ckx restart"
            return 0
    end

    _ensure_minikube
    if test ! -d "$HOME/CK-X"
        echo "📥 cloning CK-X..."
        git clone https://github.com/sailor-sh/CK-X.git "$HOME/CK-X"
    end
    cd "$HOME/CK-X"; or return 1

    echo "🚀 CK-X: checking docker compose stack..."
    if docker compose ps 2>&1 | grep -q "Up\|running"
        echo "✅ CK-X stack already up"
    else
        if string match -q "*--pull*" "$argv"
            echo "▶️  pulling images (slow, only with --pull) ..."
            docker compose pull 2>&1 | tail -20
        else
            echo "▶️  starting CK-X (docker compose up -d) ... (use ckx --pull to force image update)"
        end
        docker compose up -d 2>&1 | tail -20
        echo "⏳ waiting 5s for services to initialize..."
        sleep 5
    end
    docker compose ps 2>&1; or docker ps 2>&1 | head -20
    echo ""
    echo "✅ CK-X ready -> http://localhost:30080"
    echo "   logs:    ckx logs -f"
    echo "   stop:    ckx down  (or ckx stop)"
    echo "   ps:      ckx ps"
    echo "   minikube: kubectl get nodes  (context: minikube)"
    if command -v xdg-open >/dev/null 2>&1
        xdg-open http://localhost:30080 >/dev/null 2>&1 &
    else if command -v wslview >/dev/null 2>&1
        wslview http://localhost:30080 >/dev/null 2>&1 &
    else
        cmd.exe /c start http://localhost:30080 >/dev/null 2>&1 &
    end
end

function kstatus --description "quick status helper"
    echo "=== docker ==="; docker --version; docker compose version 2>&1 | head -1; echo
    echo "=== minikube ==="; minikube status 2>&1; or echo "not running"; echo
    echo "=== kubectl ==="; kubectl version --client 2>&1 | head -1; kubectl get nodes 2>&1 | head -20; echo
    echo "=== dojo/ckx repos ==="; ls -ld ~/ckad-dojo ~/CK-X 2>&1
end

function musashi --description "Musashi (Dojo 20) helper - single SSH instance"
    set -l sub ""
    if test (count $argv) -ge 1
        set sub $argv[1]
    end
    switch "$sub"
        case --help -h help
            echo "Usage: musashi [ckx|dojo|setup|minikube]"
            echo "  musashi        # launch Dojo 20 via ckad-dojo on minikube (single terminal, no ssh jumps)"
            echo "  musashi ckx    # open CK-X Musashi lab (ckad-020) at http://localhost:30080"
            echo "  musashi dojo   # alias for musashi"
            echo "  musashi setup  # apply Dojo 20 setup to current kube context (minikube or CK-X kind)"
            echo "  musashi status # check grading"
            echo "  musashi clean  # cleanup namespaces"
            return 0
        case ckx
            echo "🚀 Opening CK-X Musashi (ckad-020) - single SSH candidate@ckad9999"
            ckx
            echo "Select lab: CKAD Dojo Musashi - Imported from ckad-dojo (20) at http://localhost:30080"
            return 0
        case setup
            _ensure_minikube
            echo "📦 Running autonomous Dojo setup (ckad-setup.sh) for ckad-simulation20..."
            bash -c 'cd ~/ckad-dojo && ./scripts/ckad-setup.sh -e ckad-simulation20 2>&1 | tail -30'
            echo "✅ Musashi setup done"
            kubectl get ns 2>&1 | grep -E "apex|summit|pinnacle|zenith|crown|glory|legacy|mastery|ascend|triumph" | wc -l
            ls ~/ckad-dojo/exam/course/1/main.go 2>&1 | head
            return 0
        case status clean cleanup
            if test "$sub" = "clean" -o "$sub" = "cleanup"
                echo "🧹 Cleaning Musashi namespaces (single instance)"
                for ns in apex summit pinnacle zenith crown glory legacy mastery ascend triumph
                    kubectl delete ns "$ns" --ignore-not-found=true 2>&1 | tail -1
                end
                helm uninstall crown-release -n crown 2>/dev/null; or true
                echo "✅ Cleaned"
                return 0
            end
            _ensure_minikube
            set -l uv (_uv_bin)
            if test -z "$uv"
                echo "❌ uv not found (looked in PATH and ~/.local/bin)."
                return 1
            end
            bash -c "cd ~/ckad-dojo && '$uv' run ckad-dojo score -e ckad-simulation20 2>&1 | tail -100"; or bash -c 'cd ~/ckad-dojo && bash exams/ckad-simulation20/scoring-functions.sh 2>&1 | head'
            return 0
    end
    _ensure_minikube
    for p in 9090 7682
        if ss -tulpn 2>/dev/null | grep -q ":$p "
            echo "♻️  port $p busy -> freeing..."
            fuser -k $p/tcp 2>/dev/null; or true
            pkill -f "ttyd.*$p" 2>/dev/null; or true
            pkill -f "web/server.py.*$p" 2>/dev/null; or true
            sleep 1
        end
    end
    if not command -v ttyd >/dev/null 2>&1
        echo "📦 ttyd missing -> installing to /usr/local/bin/ttyd ..."
        curl -L https://github.com/tsl0922/ttyd/releases/download/1.7.7/ttyd.x86_64 -o /tmp/ttyd; and chmod +x /tmp/ttyd; and echo "password" | sudo -S mv /tmp/ttyd /usr/local/bin/ttyd 2>&1 | tail -1
    end
    cd ~/ckad-dojo; or return 1
    set -l uv (_uv_bin)
    if test -z "$uv"
        echo "❌ uv not found (looked in PATH and ~/.local/bin)."
        return 1
    end
    echo "🚀 Launching Dojo Musashi (ckad-simulation20) - 20Q 122pts 120min - http://localhost:9090 + ttyd 7682"
    ./scripts/ckad-exam.sh web -e ckad-simulation20 --skip-detection -y -q 1 --no-docs 2>&1; or $uv run ckad-dojo exam start -e ckad-simulation20 2>&1; or $uv run ckad-dojo 2>&1
end

function dojo20 --wraps musashi --description "alias for musashi"
    musashi $argv
end

# kubectl shortcut to match bash
if command -v kubectl >/dev/null 2>&1
    alias k kubectl
end

# Launcher for the customised fork in ~/ck-x (Exam 16 etc.), opens the browser
#   ck-x            start (generates kubeconfig, compose up -d) and open the UI
#   ck-x --build    rebuild facilitator+jumphost first (after editing exams/scripts)
function ck-x --description "launch ~/ck-x and open it in the browser"
    set -l dir "$HOME/ck-x"
    set -l url http://localhost:30080
    test -d $dir; or begin; echo "ck-x not found at $dir"; return 1; end
    switch "$argv[1]"
        case down stop restart logs ps
            cd $dir; and echo "▶️  ck-x $argv -> docker compose $argv"; and docker compose $argv
            return $status
        case -h --help help
            echo "Usage: ck-x [--build|down|stop|restart|logs|ps]"; return 0
    end
    _ensure_minikube; or return 1
    pushd $dir >/dev/null
    ./scripts/setup-minikube-kubeconfig.sh >/dev/null 2>&1; or echo "⚠️  kubeconfig generation failed"
    if test "$argv[1]" = --build
        echo "🔨 rebuilding facilitator + jumphost..."
        docker compose up -d --build facilitator jumphost 2>&1 | tail -5
        test $pipestatus[1] -eq 0; or begin; popd >/dev/null; return 1; end
        docker network connect minikube ck-x-jumphost-1 >/dev/null 2>&1
    end
    echo "🚀 ck-x: docker compose up -d"
    docker compose up -d --remove-orphans 2>&1 | tail -15
    test $pipestatus[1] -eq 0; or begin; popd >/dev/null; echo "❌ docker compose up failed (see above)"; return 1; end
    docker compose restart nginx >/dev/null 2>&1
    popd >/dev/null
    echo -n "⏳ waiting for $url "
    set -l up 0
    set -l code 000
    for i in (seq 1 30)
        set code (curl -s -o /dev/null -m3 -w '%{http_code}' $url)
        if string match -qr '^[23]' -- $code
            set up 1; break
        end
        echo -n "."; sleep 2
    end
    echo
    test $up -eq 1; or begin; echo "❌ $url not serving (last HTTP $code). Check: docker compose ps -a"; return 1; end
    echo "✅ ck-x ready -> $url"
    if command -sq wslview
        wslview $url >/dev/null 2>&1 &
    else if command -sq xdg-open
        xdg-open $url >/dev/null 2>&1 &
    else
        cmd.exe /c start $url >/dev/null 2>&1 &
    end
end

function ckx --description "launch ~/ck-x (alias of ck-x)"
    ck-x $argv
end
