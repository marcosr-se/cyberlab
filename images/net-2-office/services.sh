#!/bin/bash
# The computer of the office: it logs in, knocks on a door that is closed, and sends a small message.
. /run/lab/office
while true; do
  curl -s -m 3 -o /dev/null -d "user=ivan&password=$pw" http://target/login
  sleep 1
  timeout 2 bash -c "</dev/tcp/target/$closed" 2>/dev/null
  sleep 1
  echo "backup of tonight: $note" | nc -u -w1 target 5353 >/dev/null 2>&1
  sleep 1
done
