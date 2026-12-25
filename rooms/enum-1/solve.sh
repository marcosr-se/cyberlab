echo "lock=c"
cd /srv/site/public; echo "orphans=$(for f in $(find . -type f | cut -d/ -f2-); do grep -rq "\"/$f\"" . || echo "$f"; done | grep -v '^robots.txt$' | grep -v '^index.html$' | wc -l | tr -d ' ')"
L=/var/log/site/last-night.log; ip=$(grep ' 404$' $L | cut -d' ' -f2,5 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')
echo "found=$(grep " $ip " $L | grep ' 200$' | cut -d' ' -f5 | cut -d/ -f2)"
