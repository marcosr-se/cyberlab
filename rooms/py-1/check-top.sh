s=/home/student/top.py
[ -f $s ] || { echo "I cannot find /home/student/top.py."; exit 1; }
d=$(mktemp -d); chmod 755 "$d"
for w in kiwi plum fig; do
  { for x in apple pear kiwi plum fig cherry; do for _ in $(seq $((RANDOM % 9 + 1))); do echo $x; done; done; for _ in $(seq 12); do echo $w; done; } | shuf > "$d/words"; chmod 644 "$d/words"
  got=$(setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 10 python3 $s "$d/words" 2>&1 | tail -5)
  [ "$got" = "$w" ] || { echo "In this test the answer was $w, and your program printed:"; echo "$got"; exit 1; }
done
echo "Three files, three right answers."
