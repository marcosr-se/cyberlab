#!/bin/bash
# gen.py invents two switches, a week of records and four nights of the shop, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/net > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer wrong "$(got wrong)"
lab-answer who "$(got who)"
lab-answer flow "$(got flow)"
lab-answer passed "$(got passed)"
lab-answer night "$(got night)"
lab-answer page "$(got page)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
