echo "cost=$(curl -s -H "Authorization: Bearer $(cat /root/files/lola.key)" http://localhost/api/v2/orders/1042 | grep -oE '"cost":"?[0-9]+' | grep -oE '[0-9]+')"
L=/var/log/site/calls.log; w=$(grep '/api/v1/' $L | cut -d' ' -f2,4 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')
echo "old=$(grep '/api/v1/' $L | cut -d' ' -f2 | sort -u | grep -vc "$w")"
echo "walker=$w"
echo "seen=$(grep " $w GET /api/v1/" $L | grep -c ' 200$')"
echo "gift=$(grep discount $L | cut -d' ' -f2)"
echo "draw=c"
