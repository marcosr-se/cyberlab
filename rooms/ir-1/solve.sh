l=$(grep Accepted /var/log/auth.log | grep -v ada@lantern)
echo "entry=$(grep -oE 'for [a-z-]+' <<< "$l" | cut -d' ' -f2)"
w=$(cut -d' ' -f1 <<< "$l" | tr T ' ' | tr -d Z); echo "when=$w"
for b in /srv/backup/*; do [[ "$(basename "$b") 03:00:00" < "$w" ]] && last=$(basename "$b"); done; echo "backup=$last"
echo "hours=72"
sleep 1; ps aux | grep /var/tmp >&2
# These are worked out from the lesson, not from the machine.
echo "advisory=ACDF"
echo "ransom=CABDE"
echo "roles=BDF"
