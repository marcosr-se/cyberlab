#!/bin/bash
# gen.py invents the companies, the messages and the group, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/threats > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer door "$(got door)"
lab-answer honest "$(got honest)"
lab-answer money "$(got money)"
lab-answer families "$(got families)"
lab-answer quiet "$(got quiet)"
lab-answer tricks "$(got tricks)"
lab-answer chain "$(got chain)"
lab-answer victim "$(got victim)"
lab-answer fresh "$(got fresh)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
