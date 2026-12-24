#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/inbox > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer reply "$(got reply)"
lab-answer lookalike "$(got lookalike)"
lab-answer link "$(got link)"
lab-answer failed "$(got failed)"
lab-answer malware "$(got malware)"
lab-answer victim "$(got victim)"
lab-answer genuine "$(got genuine)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
