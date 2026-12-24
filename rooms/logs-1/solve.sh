cd ~/evidence
first=$(grep Accepted auth.log | grep -v 'from 10\.' | head -1)
ip=$(echo "$first" | grep -oE 'from [0-9.]+' | cut -d' ' -f2); echo "address=$ip"
echo "account=$(echo "$first" | grep -oE 'for [a-z]+' | cut -d' ' -f2)"
t=$(echo "$first" | grep -oE '[0-9]{2}:[0-9]{2}:[0-9]{2}'); h=$((10#${t%%:*})); echo "utc=$(printf %02d $(((h + 23) % 24))):${t#*:}"
echo "file=$(grep " $ip " access.log | grep ' 200 ' | grep -oE '/[^ ]+\.zip')"
echo "newuser=$(grep 'useradd -m' auth.log | awk '{print $NF}')"
echo "persist=$(grep -oE '/var/tmp/[^)]+' cron.log | sort -u)"
