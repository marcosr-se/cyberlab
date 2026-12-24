s=/home/student/errors.py
[ -f $s ] || { echo "I cannot find /home/student/errors.py."; exit 1; }
d=$(mktemp -d); chmod 755 "$d"
for n in 0 7 23; do
  { echo "INFO wind"; for _ in $(seq $n); do echo "ERROR rain"; echo "INFO light"; done; } > "$d/log"; chmod 644 "$d/log"
  got=$(setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 10 python3 $s "$d/log" 2>&1 | tail -5)
  [ "$got" = "$n" ] || { echo "With a file that has $n errors, your program printed:"; echo "$got"; exit 1; }
done
echo "Three files, three right answers."
