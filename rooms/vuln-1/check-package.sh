IFS=';' read -r station seconds < /run/lab/beacon
v=$(dpkg-query -W -f '${Status} ${Version}' lantern-beacon 2>/dev/null)
case $v in
  "install ok installed 2.2") ;;
  "install ok installed "*) echo "The version of lantern-beacon that is installed is still ${v##* }."; exit 1 ;;
  *) echo "lantern-beacon is not installed correctly. Look at it with «dpkg -l lantern-beacon». The boats need it."; exit 1 ;;
esac
c=/etc/lantern/beacon.conf
grep -q "^station=$station" $c 2>/dev/null && grep -q "^seconds=$seconds" $c || {
  echo "The version is 2.2, but the beacon has lost its settings: it is no longer the station «${station}», with a turn every ${seconds} seconds."
  [ -f $c.dpkg-old ] && echo "Your old file is still there, as $c.dpkg-old. Copy it back and restart the beacon."
  exit 1; }
[ -x /etc/station/services/beacon ] || { echo "The beacon is disabled. The boats need it."; exit 1; }
hello=$(echo LIGHT | timeout 8 nc -N -w 5 127.0.0.1 5000)
[ -n "$hello" ] || { echo "The package is right, but the beacon does not answer. Look at «station list»."; exit 1; }
grep -q "BEACON 2.2" <<< "$hello" || { echo "The new version is on the disk, but the program that is running is still the old one. What makes it start again?"; exit 1; }
grep -q "Station: $station" <<< "$hello" && grep -q "every $seconds seconds" <<< "$hello" || { echo "The file with the settings is right, but the beacon is running with other ones. Restart it."; exit 1; }
