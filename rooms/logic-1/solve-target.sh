L=/var/log/site/vouchers-last-night.log
thief=$(grep accepted $L | cut -d' ' -f2,3 | sort | uniq -d | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')
echo "thief=$thief"
n=$(grep accepted $L | grep -c " $thief "); different=$(grep accepted $L | grep " $thief " | cut -d' ' -f3 | sort -u | wc -l)
echo "loss=$(((n - different) * 20))"
