#!/bin/bash
curl -s -f -m 3 -o /dev/null http://localhost/ && ss -Hltn | grep -q ":4000 "
