#!/bin/bash
# gen.py invents the cloud of a company, with a month of calls, and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/ /var/lib/nube > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer folder "$(got folder)"
lab-answer star "$(got star)"
lab-answer count "$(got count)"
lab-answer open "$(got open)"
lab-answer stranger "$(got stranger)"
rm -rf "$A" /lab/gen.py /lab/labels.py /lab/nube.py /lab/__pycache__
chmod 700 /var/lib/nube; chown -R nube:nube /var/lib/nube
chmod 700 $H/.cloud; chmod 600 $H/.cloud/credentials $H/labels/settings.ini
chown -R student:student $H
