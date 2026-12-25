# One name for everybody, and the whole list only for the second server
named-checkconf /etc/bind/named.conf >/dev/null 2>&1 || { echo "named.conf has a mistake. This says where: named-checkconf"; exit 1; }
for _ in $(seq 10); do dig +short +time=1 +tries=1 @127.0.0.1 www.lantern.lab | grep -q 10.13.37.12 && break; sleep 0.5; done
dig +short +time=1 +tries=1 @127.0.0.1 www.lantern.lab | grep -q 10.13.37.12 || { echo "Nobody can ask for a name any more, not even for www.lantern.lab. Look with: station list"; exit 1; }
ip=$(hostname -i | awk '{print $1}')
for from in 127.0.0.1 "$ip"; do dig +time=2 +tries=1 -b "$from" @"$from" lantern.lab axfr | grep -q '^files' && { echo "A computer that is not the second server still takes the whole list. Did you restart it? station restart names"; exit 1; }; done
named-checkconf -p /etc/bind/named.conf | tr -d '\n\t' | grep -qE 'allow-transfer ?\{ *10\.13\.37\.20(/32)?; *\}' || { echo "The second server, 10.13.37.20, has to go on copying the list every night."; exit 1; }
echo "Everybody can ask for a name, and only the second server takes the whole list."
