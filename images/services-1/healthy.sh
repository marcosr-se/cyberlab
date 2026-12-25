#!/bin/bash
# Ready when every service answers, the laptop has its papers, and the first photo of Tom has arrived.
[ -e /run/lab/filled ] || { redis-cli ping | grep -q PONG && redis-cli < /run/lab/memory > /dev/null && touch /run/lab/filled; }
curl -s -m 3 http://localhost/ | grep -q "Visits today" || exit 1
smbclient -N //localhost/catalogue -c ls | grep -q prices || exit 1
[ -e /run/lab/told ] || { tar -C /run/lab/plan -c . | nc -N -w 2 10.13.37.30 1 && rm -r /run/lab/plan && touch /run/lab/told; }
[ -n "$(find /srv/photos -type f)" ]
