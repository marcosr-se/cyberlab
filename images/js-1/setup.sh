#!/bin/bash
# gen.py invents the page of payment and its six programs, and prints the answers. Nothing in it is real, and nothing in it works.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/shop > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer file "$(got file)"
lab-answer day "$(got day)"
lab-answer quiet "$(got quiet)"
lab-answer host "$(got host)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
