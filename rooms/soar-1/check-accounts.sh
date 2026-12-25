export HOME=/home/student ANSWER_PLAIN=1; cd ~/answer; T=$(mktemp); trap 'rm -f "$T"' EXIT
export ANSWER_WEEK=$T
i=2; for u in tom $(grep administrator people.csv | cut -d, -f1); do i=$((i + 2)); echo "{\"time\": \"2027-07-19T0$i:10:00Z\", \"rule\": \"account under attack\", \"user\": \"$u\", \"address\": \"203.0.113.88\", \"failures\": 5}"; done > $T
r=$(replay 2>&1) || { echo "$r"; exit 1; }
grep -q '^stop' <<< "$r" && { echo "The program stops with an account under attack: $(grep '^stop' <<< "$r" | cut -d'|' -f2)"; exit 1; }
grep -q '|lock|' <<< "$r" && { echo "It still locks accounts, so with five wrong passwords anybody can leave a person outside."; exit 1; }
for u in $(sed -n 's/.*"user": "\([a-z]*\)".*/\1/p' $T); do grep -q "|close|$u$" <<< "$r" || { echo "The sessions of $u stay open. If somebody was already inside, they still are."; exit 1; }; done
[ "$(grep -c '|wake|' <<< "$r")" -ge 2 ] || { echo "It closes the sessions, but nobody finds out about each case. Call a person."; exit 1; }
echo "The sessions close, nobody is left outside, and a person knows it."
