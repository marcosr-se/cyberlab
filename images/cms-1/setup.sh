#!/bin/bash
# gen.py invents a website with the shape of a WordPress, and prints the answers. Nothing in it runs, and nothing is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/blog > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer first "$(got first)"
lab-answer changed "$(got changed)"
lab-answer stray "$(got stray)"
lab-answer admin "$(got admin)"
lab-answer order "$(got order)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
