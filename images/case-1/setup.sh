#!/bin/bash
# gen.py invents the morning and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/queue > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer first "$(got first)"
lab-answer case "$(got case)"
lab-answer age "$(got age)"
lab-answer facts "$(got facts)"
lab-answer close "$(got close)"
lab-answer hidden "$(got hidden)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
