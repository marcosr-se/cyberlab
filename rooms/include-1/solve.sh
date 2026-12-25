echo "ticket=$(curl -s "http://localhost/old?page=../tools/close-day.php" | grep -oE 'number [0-9]+' | cut -d' ' -f2)"
echo "gets=c"
echo "cost=$(curl -s "http://localhost/card?message=%7B%7Bcost%7D%7D" | grep -oE '^[0-9.]+')"
L=/var/log/site/last-night.log; empty=$(grep 'page=offers.php' $L | head -1 | cut -d' ' -f5)
s=$(grep " $empty$" $L | cut -d' ' -f2,3 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}'); echo "seeker=$s"
echo "worked=$(grep " $s " $L | grep -v " $empty$" | grep -o 'tools/.*php' | cut -d/ -f2)"
