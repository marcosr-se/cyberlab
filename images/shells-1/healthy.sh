#!/bin/bash
# Ready when the shop answers, Lisbon has said how many boxes there are, and the stranger is inside.
curl -s -m 3 http://localhost/ | grep -q "boxes for you" || exit 1
[ -e /run/lab/told ] || { nc -N -w 2 10.13.37.66 1 < /run/lab/plan && touch /run/lab/told; }
ss -Htnp state established dst 10.13.37.66 | grep -q '"sh"'
