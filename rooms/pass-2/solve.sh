echo "kinds=b"; echo "why=c"; echo "otp=HTXH"; echo "vault=DEBCA"
L=/var/log/site/door.log; ip=$(grep ' no$' $L | cut -d' ' -f2,3 | sort -u | cut -d' ' -f1 | uniq -c | sort -nr | head -1 | awk '{print $2}')
echo "fell=$(grep " $ip " $L | grep ' yes$' | cut -d' ' -f3)"
