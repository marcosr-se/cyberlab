#!/bin/bash
# gen.py invents the day and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/zeek > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer server "$(got server)"
lab-answer long "$(got long)"
lab-answer cert "$(got cert)"
lab-answer out "$(got out)"
lab-answer dns "$(got dns)"
lab-answer beat "$(got beat)"
rm -f "$A" /lab/gen.py /lab/netpcap.py
chown -R student:student $H
