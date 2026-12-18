function az --description "miniblue local shim, shadows real az"
    set -l SUB 00000000-0000-0000-0000-000000000000
    set -l API "api-version=2022-03-01"

    if test (count $argv) -eq 0
        azlocal --help
        return 0
    end

    # az group ... -> passthrough to azlocal
    if test "$argv[1]" = "group"
        azlocal $argv
        return $status
    end

    # az appservice plan create --name PLAN -g RG [--location LOC] [--sku B1] [--is-linux]
    if test "$argv[1]" = "appservice"
        set -l name ""; set -l rg ""; set -l loc "eastus"; set -l sku "B1"
        set -l i 2
        while test $i -le (count $argv)
            switch $argv[$i]
                case --name -n
                    set i (math $i + 1); set name $argv[$i]
                case --resource-group -g
                    set i (math $i + 1); set rg $argv[$i]
                case --location -l
                    set i (math $i + 1); set loc $argv[$i]
                case --sku
                    set i (math $i + 1); set sku $argv[$i]
                case --is-linux --number-of-workers --reserved
                    # flag, ignore value-less
                case '*'
                    # ignore subcommand words like plan/create
            end
            set i (math $i + 1)
        end
        if test -z "$name" -o -z "$rg"
            echo "usage: az appservice plan create --name PLAN -g RG [--location LOC] [--sku SKU]" >&2
            return 1
        end
        curl -s -X PUT "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/serverFarms/$name?$API" \
            -H "Content-Type: application/json" \
            -d '{"location":"'$loc'","kind":"linux","sku":{"name":"'$sku'","tier":"Basic"},"properties":{"reserved":true}}'
        echo
        return 0
    end

    # az webapp ... -> translate to miniblue REST
    if test "$argv[1]" = "webapp"
        set -l rg ""; set -l name ""; set -l plan ""; set -l img ""
        set -l startup ""; set -l alwayson ""; set -l healthpath ""; set -l linuxfx ""
        set -l settings
        set -l i 2
        while test $i -le (count $argv)
            switch $argv[$i]
                case --resource-group -g
                    set i (math $i + 1); set rg $argv[$i]
                case --name -n
                    set i (math $i + 1); set name $argv[$i]
                case --plan -p
                    set i (math $i + 1); set plan $argv[$i]
                case --deployment-container-image-name
                    set i (math $i + 1); set img $argv[$i]
                case --startup-file
                    set i (math $i + 1); set startup $argv[$i]
                case --always-on
                    set i (math $i + 1); set alwayson $argv[$i]
                case --generic-configurations
                    set i (math $i + 1)
                    # expect '{"healthCheckPath": "/health"}', extract value crudely
                    set healthpath (string replace -ra '.*"healthCheckPath"\s*:\s*"([^"]+)".*' '$1' -- $argv[$i])
                case --settings
                    set i (math $i + 1)
                    # consume all following non-flag tokens as KEY=VAL
                    while test $i -le (count $argv)
                        if string match -q -- '-*' $argv[$i]
                            break
                        end
                        set -a settings $argv[$i]
                        set i (math $i + 1)
                    end
                    continue
                case --slot --output -o
                    set i (math $i + 1) # skip value
            end
            set i (math $i + 1)
        end

        # az webapp create
        if contains -- create $argv
            if test -z "$rg" -o -z "$name"
                echo "usage: az webapp create -g RG -n APP [-p PLAN] [--deployment-container-image-name IMG]" >&2
                return 1
            end
            if test -z "$img"
                set img "nginx:latest"
            end
            set -l farmid "/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/serverFarms/$plan"
            curl -s -X PUT "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name?$API" \
                -H "Content-Type: application/json" \
                -d '{"location":"eastus","kind":"app,linux,container","properties":{"serverFarmId":"'$farmid'","siteConfig":{"linuxFxVersion":"DOCKER|'$img'"}}}'
            echo
            return 0
        end

        # az webapp config appsettings set --settings K=V ...
        if contains -- appsettings $argv
            if test -z "$rg" -o -z "$name"
                echo "usage: az webapp config appsettings set -g RG -n APP --settings K=V ..." >&2
                return 1
            end
            # build json object from settings list, merge with existing so PUT does not wipe
            set -l cur (curl -s -X POST "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name/config/appSettings/list?$API")
            python3 -c 'import json,sys; cur=json.loads(sys.argv[1]); props=(cur.get("properties") or {}); [props.__setitem__(p.split("=",1)[0], p.split("=",1)[1]) for p in sys.argv[2:]]; print(json.dumps({"properties":props}))' "$cur" $settings | curl -s -X PUT "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name/config/appSettings?api-version=2022-03-01" -H "Content-Type: application/json" -d @-
            echo
            return 0
        end

        # az webapp config set --startup-file ... --always-on ... [--generic-configurations ...]
        if contains -- config $argv
            if contains -- set $argv
                if test -z "$rg" -o -z "$name"
                    echo "usage: az webapp config set -g RG -n APP [--startup-file CMD] [--always-on true] [--generic-configurations JSON]" >&2
                    return 1
                end
                # fetch current web config to preserve fields miniblue would otherwise drop
                set -l cur (curl -s "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name/config/web?$API")
                python3 -c 'import json,sys; cur=json.loads(sys.argv[1]); s,a,h,l=sys.argv[2:6]; p=(cur.get("properties") or {}); s and p.__setitem__("appCommandLine",s); a.lower()=="true" and p.__setitem__("alwaysOn",True); a.lower()=="false" and p.__setitem__("alwaysOn",False); h and p.__setitem__("healthCheckPath",h); l and p.__setitem__("linuxFxVersion",l); print(json.dumps({"properties":p}))' "$cur" "$startup" "$alwayson" "$healthpath" "$linuxfx" | curl -s -X PUT "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name/config/web?api-version=2022-03-01" -H "Content-Type: application/json" -d @-
                echo
                return 0
            end
        end

        # az webapp config show / az webapp show
        if contains -- show $argv
            if contains -- config $argv
                curl -s "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name/config/web?$API"
                echo
            else
                curl -s "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites/$name?$API"
                echo
            end
            return 0
        end

        # az webapp list -g RG
        if contains -- list $argv
            curl -s "http://localhost:4566/subscriptions/$SUB/resourceGroups/$rg/providers/Microsoft.Web/sites?$API"
            echo
            return 0
        end
    end

    # fallback: everything else goes straight to azlocal
    azlocal $argv
end
