#!/bin/bash
# gen.py invents the night and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/night > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer taken "$(got taken)"
lab-answer clock "$(got clock)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
