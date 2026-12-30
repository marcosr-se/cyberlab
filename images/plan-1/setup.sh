#!/bin/bash
# gen.py invents the plan and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/plan > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer ghost "$(got ghost)"
lab-answer slow "$(got slow)"
lab-answer release "$(got release)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
