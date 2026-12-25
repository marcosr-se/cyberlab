export HOME=/home/student ANSWER_PLAIN=1; cd ~/answer; T=$(mktemp); trap 'rm -f "$T"' EXIT
export ANSWER_WEEK=$T
one() { echo "{\"time\": \"2027-07-19T$1Z\", \"rule\": \"many failures\", $2 \"failures\": 60}"; }
{ one 02:10:00 ""; one 04:10:00 '"address": "203.0.113.70",'; } > $T
r=$(replay 2>&1) || { echo "$r"; exit 1; }
grep -q '^stop' <<< "$r" && { echo "With an alert that has no address, the program stops: $(grep '^stop' <<< "$r" | cut -d'|' -f2)"; exit 1; }
grep -q '^02:10|wake|' <<< "$r" || { echo "An alert without an address does not stop it any more. But nobody finds out that it came: call a person."; exit 1; }
grep -q '^04:10|block|203.0.113.70' <<< "$r" || { echo "After the alert without an address comes a normal one, and it does not get an answer."; exit 1; }
{ for i in $(seq 10 40); do one "13:$i:00" "\"address\": \"100.64.9.$i\","; done; one 18:10:00 '"address": "203.0.113.71",'; } > $T
r=$(replay 2>&1) || { echo "$r"; exit 1; }
n=$(grep -c '^13.*|block|' <<< "$r")
[ "$n" -gt 0 ] || { echo "The brake is too strong: in an hour with many alerts it does not answer even the first one."; exit 1; }
[ "$n" -le 10 ] || { echo "In half an hour, 31 different addresses fail, and it blocks $n. With ten or less it should already have stopped and called."; exit 1; }
grep -q '^13.*|wake|' <<< "$r" || { echo "It stops after $n, and that is good. But nobody finds out: call a person."; exit 1; }
grep -q '^18:10|block|' <<< "$r" || { echo "Five hours later there is a normal alert, and the brake is still on. Use do.last_hour, which goes down by itself."; exit 1; }
echo "It stops after $n and calls, it works again later, and an alert with a piece missing does not kill it."
