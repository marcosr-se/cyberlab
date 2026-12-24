#!/bin/bash
# Makes the packages of the station while the image is built: the beacon 2.1 and 2.2, and the horn 1.0.
set -e
cd /lab
U=/srv/updates; mkdir -p $U
# pack NAME VERSION PROGRAM "what it is"   (the settings and the news come in the variables conf and news)
pack() {
  local p; p=$(mktemp -d)
  mkdir -p "$p/DEBIAN" "$p/usr/lib/lantern" "$p/etc/lantern" "$p/usr/share/doc/$1"
  printf 'Package: %s\nVersion: %s\nArchitecture: all\nMaintainer: Lantern Station <station@lantern.example>\nDepends: python3\nSection: net\nPriority: optional\nDescription: %s\n' "$1" "$2" "$4" > "$p/DEBIAN/control"
  echo "/etc/lantern/$3.conf" > "$p/DEBIAN/conffiles"
  if [ "$1 $2" = "lantern-beacon 2.2" ]; then grep -v '# only 2.1' $3.py; else sed 's/  # only 2\.1$//' $3.py; fi | sed "s/@VERSION@/$2/" > "$p/usr/lib/lantern/$3.py"
  printf '%s\n' "$conf" > "$p/etc/lantern/$3.conf"
  printf '%s\n' "$news" | gzip -9n > "$p/usr/share/doc/$1/changelog.Debian.gz"
  find "$p" -type d -exec chmod 755 {} +; find "$p" -type f -exec chmod 644 {} +
  dpkg-deb --root-owner-group -b "$p" "$U/$1_$2_all.deb"
  rm -rf "$p"
}

old='lantern-beacon (2.1) stable; urgency=medium

  * The light turns more slowly, to save energy.

 -- Lantern Station <station@lantern.example>  Tue, 02 Jun 2026 09:00:00 +0000'
conf='# Settings of the beacon
port=5000
station=CHANGE-ME
seconds=10' news=$old pack lantern-beacon 2.1 beacon "tells the boats if the light is on"
conf='# Settings of the beacon
port=5000
station=CHANGE-ME
seconds=10
# New in 2.2
language=en' news="lantern-beacon (2.2) stable; urgency=high

  * Security: the word DEBUG no longer answers. It was left there after
    some tests, and it told everybody the settings.
  * New setting: language. Without it, the beacon speaks English.

 -- Lantern Station <station@lantern.example>  Mon, 14 Dec 2026 09:00:00 +0000

$old" pack lantern-beacon 2.2 beacon "tells the boats if the light is on"
conf='# Settings of the horn
port=7000
# The word TEST sounds the horn: on, off
test=on' news='lantern-horn (1.0) stable; urgency=medium

  * First version.

 -- Lantern Station <station@lantern.example>  Mon, 02 Mar 2026 09:00:00 +0000' pack lantern-horn 1.0 horn "the fog horn of the station"

dpkg -i $U/lantern-beacon_2.1_all.deb $U/lantern-horn_1.0_all.deb
rm $U/lantern-horn_1.0_all.deb
mkdir -p /etc/station/services
for s in beacon horn; do
  printf '#!/bin/bash\nexec setpriv --reuid www --regid www --init-groups python3 /usr/lib/lantern/%s.py\n' $s > /etc/station/services/$s
  chmod 755 /etc/station/services/$s
done
