IFS=';' read -r total odd thief < /run/lab/case; U=http://localhost:9200
type() { curl -s "$U/logs-door/_mapping" | jq -r ".[\"logs-door\"].mappings.properties.$1.type // \"nothing\""; }
[ "$(curl -s -o /dev/null -w '%{http_code}' $U/logs-door)" = 200 ] || { echo "There is no index logs-door yet."; exit 1; }
for x in "source.properties.ip ip" "event.properties.action keyword" "user.properties.name keyword" '"@timestamp" date'; do
  set -- $x; got=$(type "$1"); [ "$got" = "$2" ] || { echo "In logs-door, the type of ${1/properties./} is $got, and it should be $2. A type does not change: delete the index, and make it again."; exit 1; }
done
curl -s -X POST -o /dev/null $U/logs-door/_refresh
n=$(curl -s $U/logs-door/_count | jq .count); [ "$n" = "$total" ] || { echo "In door there are $total records, and in logs-door $n. Delete logs-door, make it, and copy them once."; exit 1; }
n=$(curl -s "$U/logs-door/_count?q=tags:%22not-understood%22" | jq .count); [ "$n" = "$odd" ] || { echo "$n records say not-understood, and it should be $odd. Did you copy them with the last version of your pipeline?"; exit 1; }
n=$(curl -s "$U/logs-door/_count?q=user.name:$thief" | jq .count); [ "$n" -gt 0 ] || { echo "The records are in logs-door, but nobody has divided them. Did they go through the pipeline?"; exit 1; }
got=$(lookup logs-door 'source.ip:"198.51.100.0/24" AND event.action:login-ok')
echo "$got" | grep -qE "^2027-02-23T2[0-9:]+Z  gate-1  login-ok  $thief  198" || { echo "I ask for a whole network, 198.51.100.0/24, and what comes back is not right. Are the time, the user and the address in their fields?"; echo "$got" | head -3; exit 1; }
[ "$(curl -s "$U/door/_count" | jq .count)" = "$total" ] || { echo "The old index door has to stay as it was, until somebody has looked at the new one."; exit 1; }
echo "The gate speaks the same language as the others. All its records are there, and none is lost."
