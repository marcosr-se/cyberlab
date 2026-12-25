#!/bin/bash
set -e
install -d -o www -g www /var/log/site
hex() { od -An -N"$1" -tx1 /dev/urandom | tr -d ' \n'; }
id=$(shuf -i 1010-7000 -n1); : > /srv/site/orders.csv; : > /var/log/site/emails.log
order() { # user, what
  id=$((id + 3)); key=$(hex 16); echo "$id;$1;$2;$key" >> /srv/site/orders.csv
  echo "To: $1  Thank you for your order $id, $2. If you change your mind: http://localhost/cancel?order=$id&key=$key" >> /var/log/site/emails.log
}
order sara "a rain gauge"; for w in "a reading lamp" "a compass" "two batteries" "a wind vane" "a barometer" "a street lamp" "a solar panel" "a map"; do order leo "$w"; done
order mia "a compass"; order mia "a storm lamp"
chown root:www /srv/site/orders.csv; chmod 640 /srv/site/orders.csv

# Last night's changes, with the page where each one began.
bad=$(shuf -n1 -e win-a-lamp lantern-prizes free-compass lamp-lottery).example
last=($(seq 2 250 | shuf -n 34))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v bad="$bad" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-03-%02dT%02d:%02d:%02dZ", h < 24 ? 16 : 17, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, who, page, from) { print clock(t), ip, who, "POST", page, from, 302 }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " "); k = split("ada iker omar nina ruth paul jon eva max sofia luis ines hugo carla dario noa alba bruno teo vera olga marc lola ivan gala rita saul elsa nico pablo", who, " ")
    shop = "https://lantern.example"; phone = "https://m.lantern.example"; pay = "https://quaypay.example"
    for (i = 1; i <= k; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(30000); from = r(3) ? shop : phone
      line(t, ip, who[i], "/login", from)
      if (i % 2) line(t += 60 + r(200), ip, who[i], "/order", from)
      if (i % 4 == 1) line(t += 90 + r(90), ip, who[i], "/paid", pay)
      if (i % 7 == 3) line(t += 40, ip, who[i], "/address", from)
      if (i % 5 == 2) line(t += 100 + r(900), ip, who[i], "/address", "https://" bad)
    }
  }' | sort > /var/log/site/changes.log
chmod 644 /var/log/site/changes.log
lab-answer website "$bad"
