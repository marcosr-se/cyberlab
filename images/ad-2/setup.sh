#!/bin/bash
# gen.py invents the directory and one day of its events, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/domain > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer rc4 "$(got rc4)"
lab-answer ntlm "$(got ntlm)"
lab-answer tier "$(got tier)"
lab-answer odd "$(got odd)"
lab-answer where "$(got where)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
