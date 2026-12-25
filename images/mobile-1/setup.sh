#!/bin/bash
# gen.py invents an app for Android that is already taken apart, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/phone > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer extra "$(got extra)"
lab-answer door "$(got door)"
lab-answer key "$(got key)"
lab-answer bridge "$(got bridge)"
lab-answer robot "$(got robot)"
lab-answer report "$(got report)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
