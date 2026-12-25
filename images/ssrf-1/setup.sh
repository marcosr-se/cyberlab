#!/bin/bash
set -e
n() { shuf -i "$1" -n1; }
mkdir -p /srv/street
while read -r name data; do [ "$name" = dog ] || echo "$data" | base64 -d > "/srv/street/$name.png"; done < /lab/pictures.txt
code=$(n 1000-9999); echo "Code of the back door: $code" > /srv/street/panel.txt
lab-answer code "$code"
install -d -o www -g www /var/log/site

# Last night: who asked for a photo, with which address, to which machine the shop went, and what it was told.
last=($(seq 2 250 | shuf -n 50)); net=($(shuf -e 203.0.113 198.51.100 192.0.2)); word=$(shuf -n1 -e nice-lamps old-lanterns sea-photos my-boat harbour-pics)
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v word="$word" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-05-%02dT%02d:%02d:%02dZ", h < 24 ? 20 : 21, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, url, to, code) { print clock(t), ip, url, to, code }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    k = split("photos.example=203.0.113.20 short.example=198.51.100.9 album.example=203.0.113.77 family.example=192.0.2.130", place, " ")
    for (i = 5; i <= 44; i++) { ip = net[1 + r(3)] "." n[i]; t = r(30000); for (j = 0; j < 1 + r(3); j++) { split(place[1 + r(k)], p, "="); line(t += 9 + r(90), ip, "http://" p[1] "/" substr("abcdefghkmnp", 1 + r(12), 1) (100 + r(900)) ".png", p[2], r(9) ? 200 : 404) } }
    for (i = 1; i <= 3; i++) { ip = net[1 + r(3)] "." n[i]; t = r(28000); home = "192.168.1." (30 + r(60)); line(t, ip, "http://" home "/lamp.png", home, "-"); line(t + 15, ip, "http://" home "/lamp.png", home, "-") }   # the photo is in their own house
    one = net[1 + r(3)] "." n[4]; t = 15000 + r(8000); s = 1 + r(4)
    for (i = 0; i < 14; i++) { to = "192.168.1." (s + i); if (to != "192.168.1.20") line(t += 2 + r(5), one, "http://" to "/", to, "-") }
    line(t += 30, one, "http://" word ".example/", "192.168.1.20", 200); line(t += 50, one, "http://" word ".example/", "192.168.1.20", 200)
    print one > "/dev/stderr"
  }' 2> /tmp/one | sort -s -k1,1 > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer visitor "$(cat /tmp/one)"; rm -f /tmp/one
lab-answer door "http://$word.example/"
