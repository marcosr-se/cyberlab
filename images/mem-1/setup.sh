#!/bin/bash
# gen.py invents the memory of a computer and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/memory > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer impostor "$(got impostor)"
lab-answer hidden "$(got hidden)"
lab-answer talks "$(got talks)"
lab-answer secret "$(got secret)"
lab-answer service "$(got service)"
lab-answer region "$(got region)"
lab-answer family "$(got family)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
