#!/bin/bash
# gen.py invents the settings of the computers and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/audit > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer share "$(got share)"
lab-answer service "$(got service)"
lab-answer drift "$(got drift)"
lab-answer nobody "$(got nobody)"
lab-answer old "$(got old)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
