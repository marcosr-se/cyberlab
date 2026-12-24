#!/bin/bash
[ "$(ss -Hltn | wc -l)" -ge 5 ] && for s in /etc/station/services/*; do kill -0 "$(cat /run/station/$(basename $s).pid)" || exit 1; done
ss -Hltn | grep -q ':41[0-4][0-9][0-9] ' && ss -Hltn | grep -q ':5000 ' && ss -Hltn | grep -q ':80 ' && ss -Hltn | grep -q ':22 '
