f=/home/student/rule.spl
[ -s $f ] || { echo "I cannot find ~/rule.spl, or it is empty."; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
people() { for i in $(seq "$1"); do echo "2027-07-12T${5:-0$4}:$((i + 10)):00Z,user$i,$2,Spain,Mail,$3"; done; }
try() {
  { echo time,user,address,country,app,result; cat; } > $T/signins.csv
  out=$(SEARCH_DATA=$T spl --csv -f $f 2>&1) || { echo "$out"; exit 1; }
  got=$(grep -oE '10\.0\.0\.[0-9]+' <<< "$out" | sort -u | tr '\n' ' ')
  [ "$got" = "$1" ] && return; echo "$2"; echo "It gives: ${got:-nothing}"; exit 1
}
people 24 10.0.0.1 failure 3 | try "10.0.0.1 " "I have tried it with an address that fails with 24 people in one hour. It has to come out."
{ people 24 10.0.0.2 success 3; for i in $(seq 30); do echo "2027-07-12T05:$((i + 10)):00Z,ada,10.0.0.3,Spain,Mail,failure"; done; } | try "" "I have tried it with 24 people that get in, and with one person who fails 30 times. Neither of them has to come out."
for h in 1 2 3 4 5 6; do echo; for i in 1 2 3; do echo "2027-07-12T0$h:1$i:00Z,user$h$i,10.0.0.4,Spain,Mail,failure"; done; done | grep . | try "" "I have tried it with 18 people that fail along six hours. In each hour there are only three, so it does not have to come out."
{ people 11 10.0.0.5 failure 3; people 10 10.0.0.6 failure 3; } | try "10.0.0.5 " "It says more than 10: with 11 people it has to come out, and with 10 it does not."
echo "It gives the same as the one of Microsoft, with six small cases."
