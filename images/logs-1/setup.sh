#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/evidence > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer address "$(got address)"
lab-answer account "$(got account)"
lab-answer utc "$(got utc)"
lab-answer file "$(got file)"
lab-answer newuser "$(got newuser)"
lab-answer persist "$(got persist)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
