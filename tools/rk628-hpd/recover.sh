#!/bin/sh
# Run once while the failed host is powered on. No background retries.
set -eu
status=/sys/kernel/debug/rk628/3-0050/hdmirx/status
pulse=/sys/bus/i2c/devices/3-0050/hdmirx/rk628/hpd_pulse
if [ "${1:-}" = "--status" ]; then
    cat "$status"
    exit 0
fi
[ "$#" -eq 0 ] || { echo "Usage: sh recover.sh [--status]" >&2; exit 2; }
[ -w "$pulse" ] || { echo "Missing or unwritable $pulse. Requires patched driver." >&2; exit 1; }
i=0
while :; do
    snapshot=$(cat "$status")
    if ! printf '%s\n' "$snapshot" | awk '
        $1=="status:" && $2=="plugin" {plug=1}
        $1=="Timing:" && $2 ~ /^0x0[pi]0$/ {zero=1}
        END {exit !(plug && zero)}'; then
        echo "No pulse. Expected plugin and zero timing."
        exit 2
    fi
    [ "$i" -ge 10 ] && break
    sleep 1
    i=$((i+1))
done
echo 1 > "$pulse"
echo "Pulse requested. Checking receiver after 5 seconds."
sleep 5
cat "$status"
