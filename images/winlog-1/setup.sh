#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/logs > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer spray "$(got spray)"
lab-answer inside "$(got inside)"
lab-answer remote "$(got remote)"
lab-answer office "$(got office)"
lab-answer word "$(got word)"
lab-answer service "$(got service)"
lab-answer clear "$(got clear)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
