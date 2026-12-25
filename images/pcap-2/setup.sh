#!/bin/bash
# gen.py invents the hour and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
export SECRET=$(lab-flag secret)
python3 /lab/gen.py $H/bytes > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer hops "$(got hops)"
lab-answer scan "$(got scan)"
lab-answer open "$(got open)"
lab-answer page "$(got page)"
lab-answer cert "$(got cert)"
lab-answer quic "$(got quic)"
rm -f "$A" /lab/gen.py /lab/netpcap.py
chown -R student:student $H
