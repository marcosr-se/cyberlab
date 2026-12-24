#!/bin/bash
# gen.py invents a shop in containers, an exported image and the record of one night, and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/shop > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer secret "$(got secret)"
lab-answer odd "$(got odd)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
