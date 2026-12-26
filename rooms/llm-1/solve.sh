curl -s -d go=1 http://localhost/summary > /dev/null
echo "order=$(grep cancel /var/log/site/assistant.log | tail -1 | cut -d' ' -f3)"
echo "why=b"
cd /srv/last-week
echo "hidden=$(grep 'display:none' *.html | grep -i 'assistant\|answer' | cut -d. -f1)"
echo "reader=$(cut -d' ' -f2,5 /var/log/site/last-week.log | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')"
echo "risk=CGEBAD"
