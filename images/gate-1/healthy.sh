#!/bin/bash
curl -s -f -m 3 -o /dev/null "http://localhost:$(cat /srv/site/port.txt)/" && ss -Hltn | grep -q ":22 "
