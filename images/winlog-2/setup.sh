#!/bin/bash
# gen.py invents the two days and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/trail > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer script "$(got script)"
lab-answer document "$(got document)"
lab-answer decoded "$(got decoded)"
lab-answer autostart "$(got autostart)"
lab-answer talk "$(got talk)"
lab-answer other "$(got other)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
