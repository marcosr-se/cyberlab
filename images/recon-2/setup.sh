#!/bin/bash
# gen.py invents the company and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/company > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer boss "$(got boss)"
lab-answer home "$(got home)"
lab-answer unknown "$(got unknown)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
