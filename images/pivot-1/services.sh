#!/bin/bash
# Starts every service of the station, and starts it again if it stops.
mkdir -p /run/station
# The other two machines start after this one: their papers are sent as soon as they listen.
send() { until tar -C /run/lab/plan/$1 -c . | nc -N -w 2 $2 1; do sleep 0.3; done; rm -r /run/lab/plan/$1; }
send office 10.13.38.20 2>/dev/null & send laptop 10.13.37.30 2>/dev/null &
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
