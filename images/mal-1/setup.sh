#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/samples > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer server "$(got server)"
lab-answer config "$(got config)"
lab-answer mutex "$(got mutex)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
