#!/bin/bash
# gen.py invents four days of an office in the cloud and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/office > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer door "$(got door)"
lab-answer prompts "$(got prompts)"
lab-answer old "$(got old)"
lab-answer app "$(got app)"
lab-answer folder "$(got folder)"
lab-answer invoice "$(got invoice)"
lab-answer file "$(got file)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
