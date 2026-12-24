f=/home/student/alarm.txt
[ -s $f ] || { echo "I cannot find ~/alarm.txt, or it is empty."; exit 1; }
. /run/lab/case
q=$(tr '\n' ' ' < $f)
# what the question answers at a given time: a list of addresses, one per line
ask() { curl -s -m 20 -G http://localhost:3100/loki/api/v1/query --data-urlencode "query=$q" --data-urlencode "time=$1"; }
r=$(ask "$when"); jq -e . >/dev/null 2>&1 <<< "$r" || { echo "Loki does not understand the question:"; echo "$r" | head -5; exit 1; }
[ "$(jq -r .data.resultType <<< "$r")" = vector ] || { echo "This gives lines, and an alarm needs a number: count them with count_over_time."; exit 1; }
ips() { ask "$1" | jq -r '.data.result[] | .metric.ip // "without address"' | sort -u; }
# quiet: normal moments all day long, far from the attack
for k in $(seq 1 14); do
  t=$((when - 10 * 3600 + k * 4500)); d=$((t - when)); [ ${d#-} -lt 1500 ] && continue
  [ $t -gt "$(date +%s)" ] && continue
  g=$(ips $t); [ -z "$g" ] || { echo "On a normal moment it must give nothing, and it gives: $(echo $g)"; [[ $g == *"$printer"* ]] && echo "That address is the printer with the old password. It fails little by little, all day long. Look at the time between the brackets."; exit 1; }
done
g=$(ips $((when + 245)))
[ "$g" = "$attacker" ] || { echo "Just after the attack it must give one address, the attacker's. It gives: ${g:-nothing}"; exit 1; }
echo "It warns about the attack, and it is quiet for the rest of the day."
