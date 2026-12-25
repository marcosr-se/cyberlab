#!/bin/bash
curl -s -m 3 http://localhost/ | grep -q "today: [0-9]" && ss -Hltn | grep -q ":22 " && ss -Hltn | grep -q ":$(cat /run/lab/old) "
