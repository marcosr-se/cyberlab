#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/hunt > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer rare "$(got rare)"
lab-answer beacon "$(got beacon)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
