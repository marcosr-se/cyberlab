#!/bin/bash
curl -s -f -m 3 -o /dev/null http://localhost/ && pgrep -f /var/tmp/.cache/helper >/dev/null
