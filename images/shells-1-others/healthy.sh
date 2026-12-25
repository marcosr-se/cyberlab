#!/bin/bash
[ "$(hostname)" = lisbon ] && p=8080 || p=80
ss -Hltn | grep -q ":$p "
