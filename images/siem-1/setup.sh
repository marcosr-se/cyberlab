#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
A=$(mktemp)
python3 /lab/gen.py /run/lab/records.json > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer gadget "$(got gadget)"
lab-answer locked "$(got locked)"
lab-answer broken "$(got broken)"
lab-answer attacker "$(got attacker)"
lab-answer host "$(got host)"
# only the check reads this
{ echo "attacker=$(got attacker)"; echo "printer=$(got printer)"; echo "when=$(got when)"; } > /run/lab/case
rm -f "$A" /lab/gen.py
