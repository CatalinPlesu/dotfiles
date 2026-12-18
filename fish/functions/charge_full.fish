# Framework battery charge limit helpers (port of shell/alias charge_full/charge_normal)

function charge_full --description "unlock Framework battery ceiling to 100%"
    echo "Unlocking battery ceiling to 100%..."
    sudo ectool fwchargelimit 100
end

function charge_normal --description "reset Framework battery ceiling to 80%"
    echo "Resetting battery ceiling to 80%..."
    sudo ectool fwchargelimit 80
end
