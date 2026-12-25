cd ~
echo "extra=$(ssh -n ada@target 'for p in 3000 7000 8080 8888 9000; do nc -z -w 1 office $p && echo $p; done')"
echo "sees=$(ssh -n -J ada@target ada@office 'echo $SSH_CONNECTION' | cut -d' ' -f1)"
sum=$(ssh -n -J ada@target ada@office sha256sum report.csv | cut -d' ' -f1); echo "good=$(sha256sum copies/* | grep $sum | sed 's/.*\///; s/.csv//')"
ssh -n -fN -L 8080:office:80 ada@target; echo "code=$(curl -s http://localhost:8080/ | sed -n 's/^Code of the day: //p')"; pkill -f 8080:office
echo "long=$(ssh -n ada@target cat /var/log/bridge/crossings.log | awk '$5 == 22 && $8 > 100000000 { print $1, $2 }')"
echo "names=$(ssh -n ada@target cat /var/log/bridge/names.log | grep -o '[^.]*\.[^.]*$' | sort | uniq -c | sort -nr | head -1 | awk '{print $2}')"
