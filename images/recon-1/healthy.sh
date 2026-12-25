#!/bin/bash
for s in /etc/station/services/*; do kill -0 "$(cat "/run/station/$(basename "$s").pid")" || exit 1; done
for p in 22 80 5432; do ss -Hltn | grep -q ":$p " || exit 1; done
[ "$(ss -Hltn | grep -vc '127.0.0.11')" -ge 5 ] && curl -s -m 2 http://localhost | grep -q 'still have: [0-9]'
