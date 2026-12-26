#!/bin/bash
# gen.py invents a week of doors, cards, visitors and keys, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/doors > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer forced "$(got forced)"
lab-answer tail "$(got tail)"
lab-answer copied "$(got copied)"
lab-answer visitor "$(got visitor)"
rm -f "$A" /lab/gen.py
chown -R student:student $H
