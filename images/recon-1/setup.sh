#!/bin/bash
set -e
S=/etc/station/services; mkdir -p $S
service() { n=$1; shift; printf '#!/bin/bash\nexec java -Xmx32m -Djava.net.preferIPv4Stack=true -cp /opt/old Old %s\n' "$*" > "$S/$n"; chmod 755 "$S/$n"; }
service shop web 0.0.0.0 80
service data data 0.0.0.0 5432 "$(shuf -i 11-97 -n1)"
version="$(shuf -i 1-4 -n1).$(shuf -i 0-9 -n1).$(shuf -i 1-9 -n1)"
panel=$(shuf -i 30000-44999 -n1)
service panel panel 0.0.0.0 "$panel" "'OLD SHOP PANEL $version, made in 2019. User: '"
# one or two more that nobody remembers
more=("print 9100 'PRINT QUEUE. 0 papers waiting.'" "files 2121 '220 Old files. Say who you are.'" "chat 6667 'The chat of the workshop. Nobody is here.'")
extra=$(shuf -i 1-2 -n1)
printf '%s\n' "${more[@]}" | shuf -n "$extra" > /tmp/more
while read -r name port text; do service "$name" say 0.0.0.0 "$port" "$text"; done < /tmp/more; rm /tmp/more
printf '#!/bin/bash\nexec /usr/sbin/sshd -D\n' > $S/ssh; chmod 755 $S/ssh; ssh-keygen -A > /dev/null
lab-answer ports $((4 + extra))
lab-answer version "$version"
cat > /root/sheet.txt <<'T'
THE OLD SHOP. It closes in June. Owner: Nina.

port   what it is      who needs it
22     ssh             the technicians
80     the old shop    customers who still have the old address
5432   its data        only the old shop, from this same machine
T

# Last night, at the wall in front of the machine: when, from where, to which port, and if there was somebody behind the door.
last=($(seq 30 250 | shuf -n 60)); net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v panel="$panel" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-04-%02dT%02d:%02d:%02dZ", h < 24 ? 20 : 21, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, port) { print clock(t), ip, port, (port in open ? "open" : "closed") }
  BEGIN {
    srand(seed); k = split(pool, n, " "); split(nets, net, " "); open[22]; open[80]; open[5432]; open[panel]
    for (i = 3; i <= 24; i++) { ip = net[1 + r(3)] "." n[i]; t = r(30000); for (j = 0; j < 2 + r(9); j++) line(t += 5 + r(40), ip, 80) }                # customers
    for (t = 60; t < 31000; t += 300) { line(t, "10.13.37.4", 22); line(t + 1, "10.13.37.4", 80); line(t + 2, "10.13.37.4", 5432) }                       # our own watchman
    split("23 23 23 445 3389 5900 8080 2323 1433 6379", common, " ")
    for (i = 25; i <= k; i++) { ip = net[1 + r(3)] "." n[i]; line(r(31000), ip, common[1 + r(10)]) }                                                        # the noise of the internet
    one = net[1] "." n[1]; m = split("21 22 23 25 53 80 110 111 135 139 143 389 443 445 587 993 995 1433 1521 2049 3306 3389 5432 5900 6379 8000 8080 8443 9200 27017", p, " ")
    p[++m] = panel; for (i = m; i > 1; i--) { j = 1 + r(i); x = p[i]; p[i] = p[j]; p[j] = x }
    t = 2000 + r(900); for (i = 1; i <= m; i++) line(t += 420 + r(300), one, p[i])
    for (i = 0; i < 4 + r(3); i++) line(t += 30 + r(60), one, 5432)
    print one > "/dev/stderr"
  }' 2> /tmp/one | sort -s -k1,1 > /var/log/wall.log
chmod 644 /var/log/wall.log
lab-answer mapper "$(cat /tmp/one)"; rm -f /tmp/one
