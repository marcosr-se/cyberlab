#!/bin/bash
[ -e /run/lab/pushed ] && curl -s -f -m 3 -o /dev/null http://localhost/api/health && curl -s -f -m 3 -o /dev/null http://localhost:3100/ready
