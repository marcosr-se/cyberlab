#!/bin/bash
# gen.py invents the folder of reports and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/reports > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer stranger "$(got stranger)"
lab-answer missed "$(got missed)"
lab-answer blind "$(got blind)"
lab-answer sure "$(got sure)"
lab-answer real "$(got real)"
lab-answer tickets "$(got tickets)"
lab-answer joins "$(got joins)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
