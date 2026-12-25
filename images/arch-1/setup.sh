#!/bin/bash
# gen.py draws the office and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/map > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer flat "$(got flat)"
lab-answer six "$(got six)"
lab-answer liar "$(got liar)"
lab-answer twin "$(got twin)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
