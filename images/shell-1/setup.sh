#!/bin/bash
# Builds the student's home with different names, numbers and flags on every start.
set -e
H=/home/student
pick() { shuf -n1 -e "$@"; }

cat > $H/welcome.txt <<'T'
Welcome aboard.

You are the new night operator of Lantern, a small weather station.
The last operator left in a hurry. Their files are still here.

Start by looking around.
T

# notes/<day>/flag.txt
day=$(pick monday tuesday wednesday thursday friday)
mkdir -p $H/notes/{monday,tuesday,wednesday,thursday,friday}
for d in monday tuesday wednesday thursday friday; do echo "Nothing to report on $d." > $H/notes/$d/report.txt; done
lab-flag walk > $H/notes/$day/flag.txt

# a hidden file
{ echo "I hide things by putting a dot in front of the name."; lab-flag hidden; } > $H/.old-operator

# two names with spaces: the example of the lesson and the exercise
echo "Milk, bread, batteries for the lamp." > "$H/shopping list.txt"
{ echo "Spaces in file names are a trap."; lab-flag spaces; } > "$H/read me first.txt"

# station.log: thousands of lines, one flag, a variable number of errors
errors=$(shuf -i 90-190 -n1)
flag=$(lab-flag grep)
awk -v errors="$errors" -v flag="$flag" -v seed="$RANDOM" 'BEGIN {
  srand(seed); total = 6000
  while (n < errors) { i = int(rand() * total) + 1; if (!(i in bad)) { bad[i] = 1; n++ } }
  secret = int(rand() * total) + 1
  while (secret in bad) secret = int(rand() * total) + 1
  split("wind rain light pressure humidity", s, " ")
  for (i = 1; i <= total; i++) {
    t = sprintf("%02d:%02d:%02d", int(i * 14 / 3600) % 24, int(i * 14 / 60) % 60, (i * 14) % 60)
    if (i in bad) print t, "ERROR", s[int(rand() * 5) + 1], "sensor not answering"
    else if (i == secret) print t, "INFO operator left this here:", flag
    else print t, "INFO", s[int(rand() * 5) + 1], "reading", int(rand() * 900) + 100
  }
}' > $H/station.log
lab-answer errors "$errors"

# visitors.txt: the most frequent name wins by a clear margin
names=(ada bruno carla diego elena farid greta hugo)
top=$(pick "${names[@]}")
{ for n in "${names[@]}"; do for _ in $(seq $(shuf -i 5-30 -n1)); do echo "$n"; done; done
  for _ in $(seq 40); do echo "$top"; done; } | shuf > $H/visitors.txt
lab-answer top "$top"

chown -R student:student $H

# lantern.key: somewhere in the system
place=$(pick /var/lib /usr/share /opt /etc /srv)/$(pick amber cedar delta ember)-$RANDOM
mkdir -p "$place"
lab-flag find > "$place/lantern.key"
chmod 755 "$place"; chmod 644 "$place/lantern.key"
