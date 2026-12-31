cd ~/audit
grep '/ticket?id=' access.log | grep ' 200 ' | sed 's|/ticket?id=||' | cut -d' ' -f3,5 | sort -u | while read -r who n; do o=$(grep "^$n," tickets.csv | cut -d, -f2); [ "$o" = "$who" ] || echo "$who"; done | sort | uniq -c | while read -r n who; do echo "reader=$who"; echo "read-count=$n"; done
bad=$(grep '__globals__' access.log | cut -d' ' -f2); echo "borrowed=$(grep " $bad office-" access.log | cut -d' ' -f3 | sort -u)"
echo "old=$(grep 'format=old' access.log | grep -v " $bad " | tail -1 | cut -c1-10)"
echo "chain=CADB"
