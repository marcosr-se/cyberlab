#!/bin/bash
read -r _ port < /run/lab/old
for p in 22 80 5432 $port; do ss -Hltn | grep -q ":$p " || exit 1; done
curl -s -m 3 http://localhost/ | grep -q "Lamps left"
