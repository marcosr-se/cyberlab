#!/bin/bash
set -e
H=/home/student
flag=$(lab-flag codes)
printf '%s' "$flag" | od -An -v -tu1 | tr -s ' \n' ' ' | sed 's/^ //; s/ $//' > $H/codes.txt
a=$(shuf -i 11-99 -n1); b=$(shuf -i 11-99 -n1)
cat > $H/riddle.py <<T
a = "$a"
b = "$b"
print(a + b, int(a) + int(b))
T
lab-answer riddle "$a$b $((a + b))"
sensors=(wind rain light pressure humidity)
for _ in $(seq 300); do
  [ $((RANDOM % 5)) = 0 ] && echo "ERROR ${sensors[$((RANDOM % 5))]}" || echo "INFO ${sensors[$((RANDOM % 5))]}"
done > $H/station.log
chown -R student:student $H
