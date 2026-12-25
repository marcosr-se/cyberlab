#!/bin/bash
# Starts every service of the station, and starts it again if it stops.
nft -f /etc/nftables.conf
mkdir -p /run/station
while true; do
  for s in /etc/station/services/*; do
    pid=/run/station/$(basename "$s").pid
    [ -x "$s" ] || continue
    [ -s "$pid" ] && kill -0 "$(cat "$pid")" 2>/dev/null && continue
    setsid "$s" >/dev/null 2>&1 &
    echo $! > "$pid"
  done
  sleep 2
done
