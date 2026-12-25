#!/bin/bash
set -e
cat > /srv/site/reviews.csv <<'R'
Ada;https://ada.example/tents;The reading lamp is small, and it gives a lot of light.
Omar;;The rain gauge arrived in two days.
Leo;;The battery pack is good for all the tents, <big or small>, and it is not heavy.
Sara;http://sara.example;My compass looks to the north. What else can I ask for?
Tom;;I bought the street lamp for my garden, and now my neighbours do not talk to me.
Mia;;The barometer is always right, and I am always wet.
R

# Last night's records. Nothing fails: the program of somebody else runs in the browser of each customer who opens the link.
install -d -o www -g www /var/log/site
last=($(seq 2 250 | shuf -n 34))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
victims=$(shuf -i 5-11 -n1)
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v victims="$victims" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-02-%02dT%02d:%02d:%02dZ", h < 24 ? 23 : 24, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, page, code, method) { print clock(t), ip, "-", method ? method : "GET", page, code }
  function find(t, ip, q) { line(t, ip, "/search?q=" q, 200) }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    k = split("lamp compass battery rain+gauge light tents street+lamp barometer heavy north", good, " ")
    h = split("lamp+%3C+30+euros battery+%3C+1+kg I+%3C3+my+compass tents+%3E+2+people", honest, " ")
    for (i = 13; i <= 34; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(30000); line(t, ip, "/", 200)
      for (j = 0; j < 1 + r(4); j++) find(t += 10 + r(60), ip, good[1 + r(k)])
      if (i % 4 == 0) find(t += 20, ip, honest[1 + r(h)])
      if (i % 7 == 0) line(t += 40, ip, "/review", 302, "POST")
    }
    trap = "%3Cscript+src%3D%2F%2Flantern-gifts.example%2Fg.js%3E%3C%2Fscript%3E"
    one = net[1] "." n[12]; t = 1000 + r(3000); line(t, one, "/", 200)
    m = split("%3Cb%3Ehi%3C%2Fb%3E %3Ci%3Ehi %3Cscript%3Ealert(1)%3C%2Fscript%3E", tries, " ")
    for (i = 1; i <= m; i++) find(t += 15 + r(30), one, tries[i])
    find(t += 90, one, trap)
    for (i = 1; i <= victims; i++) {
      ip = net[1 + r(3)] "." n[i]; s = t + 1200 + r(20000); find(s, ip, trap)
      if (i % 3 == 0) find(s + 8 + r(20), ip, trap)
      if (i % 2 == 0) line(s + 45, ip, "/", 200)
    }
  }' | sort > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer victims "$victims"
