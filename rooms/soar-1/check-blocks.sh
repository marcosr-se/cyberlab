export HOME=/home/student ANSWER_PLAIN=1; cd ~/answer; T=$(mktemp); trap 'rm -f "$T"' EXIT
export ANSWER_WEEK=$T
one() { echo "{\"time\": \"2027-07-19T0$1:10:00Z\", \"rule\": \"$2\", \"address\": \"$3\", \"failures\": 60}"; }
one 3 "many failures" 203.0.113.77 > $T; r=$(replay 2>&1) || { echo "$r"; exit 1; }
grep -q '^stop' <<< "$r" && { echo "The program stops with a normal alert: $(grep '^stop' <<< "$r" | cut -d'|' -f2)"; exit 1; }
b=$(grep -o 'block|203.0.113.77 .*' <<< "$r" | cut -d' ' -f2)
[ -n "$b" ] || { echo "An address from outside with 60 failures has to be blocked, and your program does not do it."; exit 1; }
[ "$b" = ever ] && { echo "It still blocks for ever. Say for how many minutes."; exit 1; }
[ "${b%.*}" -le 1440 ] || { echo "$b minutes are more than a day. Choose something shorter: the alarm will come back if they do."; exit 1; }
n=0; tail -n +2 ours.csv | cut -d, -f1 > $T.o; : > $T
while read -r a; do n=$((n + 1)); one $n "many failures" $a >> $T; one $((n + 4)) "too many requests" $a >> $T; done < $T.o; rm -f $T.o
r=$(replay 2>&1) || { echo "$r"; exit 1; }
grep -q '^stop' <<< "$r" && { echo "The program stops with an address of ours: $(grep '^stop' <<< "$r" | cut -d'|' -f2)"; exit 1; }
x=$(grep -o 'block|[0-9.]*' <<< "$r" | head -1 | cut -d'|' -f2)
[ -z "$x" ] || { echo "It has blocked $x, and that one is in ours.csv: $(grep "^$x," ours.csv | cut -d, -f2)."; exit 1; }
grep -q '|wake|' <<< "$r" || { echo "It does not block ours, and that is good. But nobody finds out: call a person."; exit 1; }
echo "Strangers are out for $b minutes, and with ours a person decides."
