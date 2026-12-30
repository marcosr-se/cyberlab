#!/bin/bash
[ -e /run/lab/loaded ] && curl -s -f -m 3 -o /dev/null http://localhost:9200/
