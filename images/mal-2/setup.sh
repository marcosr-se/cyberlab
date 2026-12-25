#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real, and nothing in it can run.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/document > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer box "$(got box)"
lab-answer start "$(got start)"
lab-answer program "$(got program)"
lab-answer server "$(got server)"
lab-answer mark "$(got mark)"
lab-answer talk "$(got talk)"
lab-answer packed "$(got packed)"
lab-answer can "$(got can)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
