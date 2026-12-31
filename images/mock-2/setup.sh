#!/bin/bash
# gen.py invents a day of records and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/records > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer planned "$(got planned)"
lab-answer other "$(got other)"
lab-answer domain "$(got domain)"
lab-answer opened "$(got opened)"
lab-answer download "$(got download)"
lab-answer task "$(got task)"
lab-answer account "$(got account)"
lab-answer hop "$(got hop)"
lab-answer erased "$(got erased)"
lab-answer folder "$(got folder)"
lab-answer mega "$(got mega)"
lab-answer leaves "$(got leaves)"
rm -f "$A" /lab/gen.py
chown -R student:student $H; chmod 755 $H
