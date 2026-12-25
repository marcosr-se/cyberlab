#!/bin/bash
# gen.py invents the week and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/answer > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer mttr "$(got mttr)"
lab-answer harm "$(got harm)"
lab-answer weapon "$(got weapon)"
lab-answer silent "$(got silent)"
lab-answer lie "$(got lie)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
