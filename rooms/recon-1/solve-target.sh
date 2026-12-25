echo "mapper=$(cut -d' ' -f2,3 /var/log/wall.log | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')"
