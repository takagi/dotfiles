#!/bin/bash

# Terminate already running bar instances
killall -q polybar

# Wait until the processes have been shut down
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done

# One bar per monitor, from "OUTPUT DPI" lines in ~/.config/polybar/monitors (hosts/$(hostname))
if [[ -f ~/.config/polybar/monitors ]]; then
    while read -r monitor dpi; do
        [[ -z "$monitor" || "$monitor" == \#* ]] && continue
        MONITOR=$monitor DPI=$dpi polybar example &
    done < ~/.config/polybar/monitors
else
    polybar example &
fi
