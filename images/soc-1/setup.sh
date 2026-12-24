#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/shift > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer scanner "$(got scanner)"
lab-answer city "$(got city)"
lab-answer victim "$(got victim)"
lab-answer missed "$(got missed)"
lab-answer first "$(got first)"
lab-answer noisy "$(got noisy)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
