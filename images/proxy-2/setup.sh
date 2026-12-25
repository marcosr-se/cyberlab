#!/bin/bash
set -e
n() { echo $((${1%-*} + (RANDOM * 32768 + RANDOM) % (${1#*-} - ${1%-*} + 1))); }
hex() { od -An -N"$1" -tx1 /dev/urandom | tr -d ' \n'; }
if [ -f /lab/ship-lamp.svg ]; then cp /lab/ship-lamp.svg /srv/site/; fi      # only in the rehearsal without Docker
cd /srv/site; mkdir -p /root/files
echo '{"home":"http://127.0.0.1:8088"}' > settings.json
s=$(hex 16); echo "$s" > /root/files/mia.session; echo "{\"$s\":\"mia\"}" > sessions.json
phone=6$(n 10000000-99999999)
{ echo "customer,address,phone"; echo "mia,Harbour street 4,$phone"; echo "leo,Mill road 12,6$(n 10000000-99999999)"; echo "nina,Hill square 1,6$(n 10000000-99999999)"; } > customers.csv
lab-answer photo "$phone"
chown www sessions.json customers.csv; chmod 600 sessions.json customers.csv

# Last night in the cache. The copies lived for one hour
install -d -o www -g www /var/log/site
last=($(seq 2 250 | shuf -n 60)); net=($(shuf -e 203.0.113 198.51.100 192.0.2)); names=($(shuf -e win-lamp lucky big-prize free-light golden-lamp surprise))
num=($(shuf -i 10-99 -n 2)); many=$(n 5-12)
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v page="/account/${names[0]}-${num[0]}.png" -v own="/account/${names[1]}-${num[1]}.png" -v many="$many" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-07-%02dT%02d:%02d:%02dZ", h < 24 ? 12 : 13, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, i, p, how) { print clock(t), ip[i], ses[i], p, how }
  function hex(  s, j) { s = ""; for (j = 0; j < 8; j++) s = s substr("0123456789abcdef", 1 + r(16), 1); return s }
  function shared(t, i, p) { line(t, i, p, t < fresh[p] ? "hit" : "miss"); if (t >= fresh[p]) fresh[p] = t + 3600 }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    for (i = 1; i <= 60; i++) { ip[i] = net[1 + r(3)] "." n[i]; ses[i] = i % 3 ? hex() : "-" }
    k = split("/lamps /photos/ship-lamp.svg /photos/compass.svg /style.css", all, " ")
    for (t = 60; t < 28000; t += 40 + r(150)) {
      i = 1 + r(60); shared(t, i, all[1 + r(k)])
      if (ses[i] != "-" && r(3) == 0) line(t + 9, i, "/account", "miss")
    }
    # The page of one person, kept as if it were a photo, and everybody who has opened the same link in that hour
    t = 7000 + r(9000); line(t, 1, page, "miss"); line(t + 25 + r(20), 1, page, "hit")
    for (i = 1; i <= many; i++) { u = t + 120 + r(3000); line(u, 1 + i, page, "hit"); if (i % 3 == 2) line(u + 15 + r(90), 1 + i, page, "hit") }
    # Another person: nobody else opened that one
    t = 2000 + r(20000); line(t, 40, own, "miss"); for (j = 0; j < 3; j++) line(t += 20 + r(60), 40, own, "hit")
    # A robot without a session. It is sent to the front page, and that is not kept
    t = r(20000); for (j = 0; j < 6; j++) line(t += 1 + r(3), 42, "/account/" substr("abcdef", j + 1, 1) ".png", "miss")
  }' | sort -s -k1,1 > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer page "/account/${names[0]}-${num[0]}.png"
lab-answer people "$many"
