#! /bin/bash

# Terminate already running bar instances
killall -q conky

# Wait until the processes have been shut down
while pgrep -u $UID -x conky >/dev/null; do sleep 1; done

# Launch conky, one per monitor
n=$(xrandr --listmonitors | head -1 | awk '{print $2}')
for ((i = 0; i < n; i++)); do
    conky -c ~/.config/conky/Mintaka/Mintaka.conf -m "$i" &
done
wait
