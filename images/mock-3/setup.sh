#!/bin/bash
# gen.py invents the company, its database and a month of visits, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/audit > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer reader "$(got reader)"
lab-answer read-count "$(got read-count)"
lab-answer borrowed "$(got borrowed)"
lab-answer old "$(got old)"
rm -f "$A" /lab/gen.py
chown -R student:student $H; chmod 755 $H
