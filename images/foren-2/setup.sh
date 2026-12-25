#!/bin/bash
# gen.py invents the computer and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/disk > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer gone "$(got gone)"
lab-answer present "$(got present)"
lab-answer stick "$(got stick)"
lab-answer created "$(got created)"
lab-answer out "$(got out)"
lab-answer visited "$(got visited)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
