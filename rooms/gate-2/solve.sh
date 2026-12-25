L=/var/log/site/tests.log
echo "curious=$(grep '/booking?id=' $L | cut -d' ' -f3,5 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | awk '$2 != "office" {print $2; exit}')"
echo "left=$(grep '%2F' $L | grep ' 200$' | sed 's/.*%2F//; s/ .*//')"
