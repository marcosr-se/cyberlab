#!/bin/bash
[ "$(hostname)" = web ] && p=80 || p=5514
ss -Hltn | grep -q ":$p "
