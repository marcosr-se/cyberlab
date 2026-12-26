cd /home/student/change
put() { awk -v k="$2:" -v v="$3" 'index($0, k) == 1 { print k " " v; next } { print }' "$1" > .x; cat .x > "$1"; }
addr() { grep "^$1," machines.csv | cut -d, -f2; }
old=$(addr orders-db); new=$(addr orders-db-new)
used=$(tail -n +2 connections.csv | cut -d, -f3 | sort -u)
put request.txt "it touches" "$(echo $used | sed 's/ /, /g')"
put request.txt "who says yes" "$(grep '^orders-db,' programs.csv | cut -d, -f2)"
put request.txt "who is told" "$(for p in $used; do grep "^$p," programs.csv | cut -d, -f2; done | sort -u | tr '\n' ' ')"
down=$(grep ',closed$' plan.csv | grep -v wrong | cut -d, -f2 | awk '{s += $1} END {print s}'); back=$(grep wrong plan.csv | cut -d, -f2)
put request.txt downtime "$down minutes"
while IFS=, read -r l d f t; do
  n=$((10#${t%:*} * 60 + 10#${t#*:} - 10#${f%:*} * 60 - 10#${f#*:}))
  case "$d$f" in Friday*|*November*|*02:30) continue;; esac
  [ $n -ge $((down + back)) ] && { put request.txt window "$l"; put notice.txt day "$d"; put notice.txt "closed from" "$f"; put notice.txt "open again, at the latest" "$t"; }
done < <(tail -n +2 windows.csv)
for n in 1 2 3 4; do grep -q 'orders 4.7' tests/$n.txt && ! grep -qE 'FAILED|not tried' tests/$n.txt && put request.txt "test results" "trial $n"; done
# the firewall: each line of the old machine, with the new address
grep "$old" allow.txt | sed "s/$old/$new/" | while read -r r; do grep -qF "$r" allow.txt || echo "$r" >> allow.txt; done
# the order: again and again, the ones that already have all they need
seen=" "
for i in 1 2 3 4 5 6 7 8 9; do while IFS=, read -r s need _; do
  case $s in door-cards|cameras) continue;; esac; [[ $seen == *" $s "* ]] && continue; ok=1
  for n in $need; do [ "$n" = - ] || [[ $seen == *" $n "* ]] || ok=; done
  [ -n "$ok" ] && { seen="$seen$s "; echo "$s" >> order.txt; }
done < <(tail -n +2 services.csv); done
# the papers
for p in procedure-copies procedure-restart emergency-card; do grep -q "$old" papers/$p.txt || continue; sed "s/$old/$new/; s/^version [0-9]*/version 9/" papers/$p.txt > .x; cat .x > papers/$p.txt; done
sed "s/\.${old##*.} orders-db/.${new##*.} orders-db/; s/^version 7/version 8/" papers/drawing.txt > .x; cat .x > papers/drawing.txt
c=$(grep 'IS CLOSED' morning.log | cut -d' ' -f1); o=$(grep 'IS OPEN' morning.log | cut -d' ' -f1)
put closing.txt result "done"; put closing.txt "shop closed at" "$c"; put closing.txt "shop open again at" "$o"
put closing.txt "real downtime" "$((10#${o%:*} * 60 + 10#${o#*:} - 10#${c%:*} * 60 - 10#${c#*:})) minutes"
put closing.txt "what was different from the plan" "the labels failed, because their exception was not in the settings"
put closing.txt "what is left to do" "switch off the old machine, and take its seven lines away"
rm -f .x
