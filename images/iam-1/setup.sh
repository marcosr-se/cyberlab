#!/bin/bash
# gen.py invents the people, their permissions and the cards, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/access > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer back "$(got back)"
lab-answer creep "$(got creep)"
lab-answer both "$(got both)"
lab-answer card "$(got card)"
lab-answer glass "$(got glass)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
