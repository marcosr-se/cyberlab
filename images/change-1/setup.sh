#!/bin/bash
# gen.py invents the change number 118 of Lantern and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/change > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer forgotten "$(got forgotten)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
