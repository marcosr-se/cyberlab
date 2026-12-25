export HOME=/home/student ANSWER_PLAIN=1; cd ~/meridian/3-answer; T=$(mktemp); trap 'rm -f "$T"' EXIT
export ANSWER_WEEK=$T
one() { echo "{\"time\": \"2027-11-29T$1Z\", \"rule\": \"new destination\", \"machine\": \"files\", ${2:+\"address\": \"$2\", }\"sent\": 5000000}"; }
go() { r=$(replay 2>&1) || { echo "$r"; exit 1; }; grep -q '^stop' <<< "$r" && { echo "$1, the program stops: $(grep '^stop' <<< "$r" | cut -d'|' -f2)"; exit 1; }; true; }
one 03:10:00 203.0.113.251 > $T; go "With a normal alert"
b=$(grep -o 'block|203.0.113.251 .*' <<< "$r" | cut -d' ' -f2)
[ -n "$b" ] || { echo "A machine sends 5 MB to an address that nobody knows, and your program does not cut it."; exit 1; }
[ "$b" = ever ] && { echo "It blocks for ever. Say for how many minutes."; exit 1; }
[ "${b%.*}" -le 1440 ] || { echo "$b minutes are more than a day. Choose something shorter: if they call again, the alarm comes back."; exit 1; }
grep -q '|wake|' <<< "$r" || { echo "It cuts the call, and nobody finds out. Something is leaving: ring the phone too."; exit 1; }
: > $T; n=0; while read -r a; do n=$((n + 1)); one 0$n:10:00 "$a" >> $T; done < <(tail -n +2 ours.csv | cut -d, -f1); go "With an address of ours"
x=$(grep -o 'block|[0-9.]*' <<< "$r" | head -1 | cut -d'|' -f2)
[ -z "$x" ] || { echo "It has cut $x, and that one is in ours.csv: $(grep "^$x," ours.csv | cut -d, -f2)."; exit 1; }
[ "$(grep -c '|wake|' <<< "$r")" = $n ] || { echo "It does not cut ours, and that is good. But the phone has to ring for each one."; exit 1; }
{ one 02:10:00 ""; one 04:10:00 203.0.113.252; } > $T; go "With an alert that has no address"
grep -q '^02:10|wake|' <<< "$r" || { echo "An alert without an address does not stop it. But nobody finds out that it came."; exit 1; }
grep -q '^04:10|block|' <<< "$r" || { echo "After an alert without an address comes a normal one, and it is not cut."; exit 1; }
{ for i in $(seq 10 40); do one 13:$i:00 100.65.9.$i; done; one 18:10:00 203.0.113.253; } > $T; go "With many alerts"
n=$(grep -c '^13.*|block|' <<< "$r")
[ "$n" -gt 0 ] || { echo "The brake is too strong: in an hour with many alerts it does not cut even the first one."; exit 1; }
[ "$n" -le 5 ] || { echo "In half an hour come 31 new addresses, and it cuts $n. After five it has to stop, and only ring."; exit 1; }
last=$(grep '^13.*|block|' <<< "$r" | tail -1 | cut -d'|' -f1); k=0
while IFS='|' read -r t kind _; do [ "$kind" = wake ] && [[ $t > $last && $t < 14:00 ]] && k=1; done <<< "$r"
[ $k = 1 ] || { echo "It stops after $n, and that is good. But nobody finds out that it has stopped: ring with a sentence of its own."; exit 1; }
grep -q '^18:10|block|' <<< "$r" || { echo "Five hours later there is a normal alert, and the brake is still on. Use do.last_hour, which goes down by itself."; exit 1; }
echo "It cuts strangers for $b minutes, never ours, stops after $n in an hour, and somebody always knows."
