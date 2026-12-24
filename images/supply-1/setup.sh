#!/bin/bash
# gen.py invents the case and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/shop > "$A"
mv $H/.central /srv/central
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer count "$(got count)"
lab-answer parent "$(got parent)"
lab-answer used "$(got used)"
lab-answer impostor "$(got impostor)"
lab-answer changed "$(got changed)"
lab-answer who "$(got who)"
rm -rf "$A" /lab/gen.py /lab/classes
chown -R root:root /srv/central; chmod -R a+rX /srv/central
chown -R student:student $H
