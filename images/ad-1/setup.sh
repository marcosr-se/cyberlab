#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/office > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer ou "$(got ou)"
lab-answer hidden "$(got hidden)"
lab-answer screen "$(got screen)"
lab-answer helper "$(got helper)"
lab-answer old "$(got old)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
