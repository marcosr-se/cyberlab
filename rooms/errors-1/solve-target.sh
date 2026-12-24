echo "hunter=$(grep ' 500' /var/log/site/last-night.log | cut -d' ' -f2,5 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')"
