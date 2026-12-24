#!/bin/bash
# gen.py invents the repository of the shop, with its history, and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/shop /srv/site/keys.csv > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer second "$(got second)"
lab-answer place "$(got place)"
lab-flag flag > /srv/site/flag.txt
chown root:www /srv/site/keys.csv /srv/site/flag.txt
chmod 640 /srv/site/keys.csv /srv/site/flag.txt
rm -f "$A" /lab/gen.py
chown -R student:student $H
