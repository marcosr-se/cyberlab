#!/bin/bash
# gen.py invents a week of records of Lantern and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/signs > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer walk "$(got walk)"
lab-answer stranger "$(got stranger)"
lab-answer names "$(got names)"
lab-answer folder "$(got folder)"
lab-answer climb "$(got climb)"
lab-answer middle "$(got middle)"
lab-answer twice "$(got twice)"
lab-answer eight "$(got eight)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
