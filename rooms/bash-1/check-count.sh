s=/home/student/count.sh
run() { setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 10 "$s" "$@" 2>&1 | tr -d ' '; }
[ -f $s ] || { echo "I cannot find /home/student/count.sh."; exit 1; }
[ -x $s ] || { echo "count.sh cannot be run. Which permission is missing?"; exit 1; }
d=$(mktemp -d); chmod 755 "$d"
for name in one.log "night shift.log" empty.log; do
  n=$((RANDOM % 40 + 3)); [ "$name" = empty.log ] && n=0
  { for _ in $(seq $n); do echo "ERROR wind"; done; echo "INFO rain"; } > "$d/$name"; chmod 644 "$d/$name"
  got=$(run "$d/$name")
  [ "$got" = "$n" ] || { echo "With a file called \"$name\" that has $n errors, your script printed: $got"; exit 1; }
done
echo "It works with three files that you had never seen."
