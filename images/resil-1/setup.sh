#!/bin/bash
# gen.py invents the shop, its copies and the fire, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/fire > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer good "$(got good)"
lab-answer lost "$(got lost)"
lab-answer burnt "$(got burnt)"
lab-answer locked "$(got locked)"
lab-answer order "$(got order)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
