#!/bin/bash
# gen.py invents the scan and prints its answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/scan /lab/debs > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer highest "$(got highest)"
lab-answer known "$(got known)"
lab-answer first "$(got first)"
lab-answer machine "$(got machine)"
lab-answer false "$(got false)"
got horn > /run/lab/horn
rm -f "$A" /lab/gen.py
chown -R student:student $H

# The three packages of the distribution, as they would be after an update of the system
for p in /lab/debs/*; do dpkg-deb --root-owner-group -b "$p" "$p.deb" >/dev/null; done
dpkg -i /lab/debs/*.deb >/dev/null; rm -rf /lab/debs

# The settings of this station: they are not the ones that come with the package
station=$(shuf -n1 -e "North Cape" "Gull Rock" "Long Island" "Red Sands"); seconds=$(shuf -i 11-29 -n1)
sed -i "s/^station=.*/station=$station/; s/^seconds=.*/seconds=$seconds/" /etc/lantern/beacon.conf
echo "key=$(od -An -N6 -tx1 /dev/urandom | tr -d ' \n')" >> /etc/lantern/beacon.conf
chgrp www /etc/lantern/beacon.conf; chmod 640 /etc/lantern/beacon.conf
echo "$station;$seconds" > /run/lab/beacon
