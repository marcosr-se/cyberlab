#!/bin/bash
# gen.py invents the permissions of a company and a month of calls, and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/ > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer open "$(got open)"
lab-answer outsider "$(got outsider)"
lab-answer took "$(got took)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
