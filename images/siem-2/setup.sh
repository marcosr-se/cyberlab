#!/bin/bash
# gen.py invents a day of records and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp); install -d -o www -g www /var/log/site
python3 /lab/gen.py $H/records > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer user "$(got user)"
lab-answer hour "$(got hour)"
lab-answer country "$(got country)"
lab-answer shells "$(got shells)"
lab-answer spray "$(got spray)"
lab-answer office "$(got office)"
lab-answer program "$(got program)"
lab-answer destination "$(got destination)"
rm -f "$A" /lab/gen.py
chown -R student:student $H; chmod 755 $H
