#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
export SECRET=$(lab-flag secret)
python3 /lab/gen.py $H/capture > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer victim "$(got victim)"
lab-answer file "$(got file)"
lab-answer hash "$(got hash)"
lab-answer scanned "$(got scanned)"
lab-answer open "$(got open)"
lab-answer password "$(got password)"
lab-answer domain "$(got domain)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
