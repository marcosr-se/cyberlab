echo "who=b"; echo "cloud=c"
echo "code=$(curl -s "http://localhost/photo?from=http://192.168.1.20/" | grep -oE 'door: [0-9]+' | cut -d' ' -f2)"
L=/var/log/site/last-night.log
v=$(grep ' 192.168.1' $L | cut -d' ' -f2,4 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}'); echo "visitor=$v"
echo "door=$(grep "$v" $L | grep ' 192.168.1' | grep ' 200$' | cut -d' ' -f3 | sort -u)"
