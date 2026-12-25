f=/home/student/rule.kql
[ -s $f ] || { echo "I cannot find ~/rule.kql, or it is empty."; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
lines() { for _ in $(seq "$1"); do echo "2027-07-12T0$5:00:00Z,$2,$3,Spain,Mail,$4"; done; }
try() { # the records, and what has to come out
  { echo time,user,address,country,app,result; cat; } > $T/signins.csv
  out=$(SEARCH_DATA=$T kql --csv -f $f 2>&1) || { echo "$out"; exit 1; }
  got=$(grep -oE '10\.0\.0\.[0-9]+' <<< "$out" | sort -u | tr '\n' ' ')
  [ "$got" = "$1" ] && return; echo "$2"; echo "It gives: ${got:-nothing}"; exit 1
}
{ lines 30 ada 10.0.0.1 failure 3; lines 1 ada 10.0.0.1 success 4; } | try "10.0.0.1 " "I have tried it with an address that fails 30 times and then gets in. It has to come out."
{ lines 30 ada 10.0.0.2 failure 3; lines 40 tom 10.0.0.3 success 3; lines 1 tom 10.0.0.3 failure 3; } | try "" "I have tried it with an address that only fails, and with another one that almost always gets in. Neither of them has to come out."
{ lines 21 ada 10.0.0.4 failure 3; lines 1 ada 10.0.0.4 success 4; lines 20 tom 10.0.0.5 failure 3; lines 1 tom 10.0.0.5 success 4; } | try "10.0.0.4 " "The rule of Splunk says more than 20: with 21 failures it has to come out, and with 20 it does not."
echo "It gives the same as the one of Splunk, with four small cases."
