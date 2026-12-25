cd /home/student/devices || exit 1
t=$(sed 's/^ *//; s/ *$//; s#^\./##' traps.txt | grep -v '^$' | grep -vx 'files/accounts/passwords-old.txt' | tail -1)
[ -n "$t" ] || { echo "In traps.txt there is only the one of Ada. Add the path of yours, on a line of its own."; exit 1; }
[[ $t == files/* ]] || { echo "Write the path as Ada did, beginning with files/. It says: $t"; exit 1; }
[ -f "$t" ] || { echo "traps.txt says $t, and that file does not exist."; exit 1; }
[ -s "$t" ] || { echo "$t is empty. Whoever opens it knows at once that it is a trap."; exit 1; }
grep -v ' backup ' files.log | grep -q " $t$" && { echo "People open $t for their work, so your alarm would ring every day. Choose a file that nobody needs."; exit 1; }
grep -qiE 'trap|honey|fake|bait|canary' <<< "$t" && { echo "The name $t says what it is. Choose one that a thief would want to open."; exit 1; }
grep -q -F -e "$(cat /run/lab/word)" -e lantern-setup "$t" && { echo "There is a real password inside. A trap never gives anything real."; exit 1; }
echo "$t is there, nobody needs it, and it gives nothing away."
