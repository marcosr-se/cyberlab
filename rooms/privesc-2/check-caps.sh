# The small piece stays, the big one goes, and the backup goes on
now=$(getcap -r / 2>/dev/null)
grep -q '/usr/local/bin/lantern-web cap_net_bind_service=ep' <<< "$now" || { echo "The website of the warehouse has lost its piece, and on a normal server it could not open port 80 any more."; exit 1; }
rest=$(grep -v '/usr/local/bin/lantern-web ' <<< "$now")
[ -n "$rest" ] && { echo "Somebody without root still gets a piece of root here: $rest"; exit 1; }
[ -u /usr/local/bin/pack ] && { echo "Now pack has the letter s, and that is worse."; exit 1; }
rm -f /var/backups/lantern/orders.tgz; bash /opt/lantern/backup.sh 2>/dev/null; tar -tf /var/backups/lantern/orders.tgz 2>/dev/null | grep -q april || { echo "The backup of the night does not work any more: bash /opt/lantern/backup.sh"; exit 1; }
echo "Only the website has a piece, the smallest one, and the backup is made."
