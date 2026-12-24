s=/home/student/worst.sh
run() { setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 10 "$s" "$@"; }
[ -x $s ] || { echo "/home/student/worst.sh does not exist or cannot be run."; exit 1; }
d=$(mktemp -d); chmod 755 "$d"
for w in rain light humidity; do
  f="$d/log of $w"
  { for x in wind rain light pressure humidity; do for _ in $(seq $((RANDOM % 12 + 1))); do echo "ERROR $x"; done; done
    for _ in $(seq 20); do echo "ERROR $w"; done; for _ in $(seq 60); do echo "INFO pressure"; done; } | shuf > "$f"; chmod 644 "$f"
  got=$(run "$f" 2>&1)
  [ "$got" = "$w" ] || { echo "In this test the worst sensor was $w, and your script printed: $got"; exit 1; }
done
run "$d/nothing-here" >/dev/null 2>&1 && { echo "When the file does not exist, the exit code must be 1."; exit 1; }
echo "Three logs, three right answers, and it notices when the file is missing."
