#!/bin/bash
set -e
cd /srv/site
mkdir -p manuals/guides manuals-draft news office
n() { shuf -i "$1" -n1; }
file() { cat > "$1"; }
file manuals/lamp.txt <<< $'Reading lamp\n1. Put the lamp on something flat.\n2. Press the button once for a soft light, and twice for a strong one.'
file manuals/barometer.txt <<< $'Barometer\n1. Hang it inside the house, far from the window.\n2. If the needle falls quickly, take your umbrella.'
file manuals/compass.txt <<< $'Compass\n1. Keep it away from your phone.\n2. The red end looks to the north.'
file manuals/guides/batteries.txt <<< $'Which battery do I need?\nLamps: two of the big ones.\nBarometers: none.'
file manuals/guides/cleaning.txt <<< $'How to clean everything\nA dry cloth. Never water.'
file manuals-draft/heater.txt <<< $'Heater for tents\nDraft. Do not publish: it is not on sale until the summer.'
file news/1.txt <<< $'We open on Saturdays\nFrom ten to two, from the first week of March.'
file news/2.txt <<< $'Compasses are back\nAll the sailors who were waiting: they are here.'
file news/3.txt <<< $'Thank you\nTen years selling light.'
file office/prices.txt <<< $'Prices for shops. Only for the team\nReading lamp: '"$(n 12-19)"$' euros\nBarometer: '"$(n 50-70)"$' euros'
file office/suppliers.txt <<< $'Who sells to us. Only for the team\nLamps: Fanal, '"$(n 6-9)"$' euros each\nCompasses: Nordwind, '"$(n 14-21)"$' euros each'
file office/salaries.txt <<< $'Salaries of the year. Only for the team\nNina: '"$(n 21-26)"$'400\nLeo: '"$(n 21-26)"$'100'
file office/holidays.txt <<< $'Who is away in August. Only for the team\nLeo: the first two weeks. The alarm of the shop is off on the '"$(n 3-12)"$'th.'
chown -R nina:team office manuals-draft
chmod 755 . manuals manuals/guides manuals-draft news office; chmod 644 manuals/*.txt manuals/guides/*.txt manuals-draft/* news/* office/*

# Last night's records: customers, an old link from a forum that goes out and comes back, somebody who only tries, and somebody who gets it.
install -d -o www -g www /var/log/site
taken=$(shuf -n1 -e suppliers salaries holidays)
last=($(seq 2 250 | shuf -n 22))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v taken="$taken" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-02-%02dT%02d:%02d:%02dZ", h < 24 ? 16 : 17, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, page, code) { print clock(t), ip, "-", "GET", page, code }
  function manual(t, ip, name, code) { line(t, ip, "/manual?file=" name, code) }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    k = split("lamp.txt barometer.txt compass.txt guides/batteries.txt guides/cleaning.txt guides%2Fbatteries.txt guides%2Fcleaning.txt", good, " ")
    for (i = 3; i <= 20; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(30000); line(t, ip, "/", 200)
      for (j = 0; j < 2 + r(5); j++) manual(t += 20 + r(80), ip, good[1 + r(k)], 200)
      if (i % 3 == 0) line(t += 30, ip, "/news?page=" 1 + r(3), 200)
      if (i % 5 == 0) manual(t += 15, ip, "lantern.txt", 404)
      if (i % 6 == 0) line(t += 15, ip, "/news?page=4", 404)
    }
    for (i = 21; i <= 22; i++) manual(r(30000), net[1 + r(3)] "." n[i], "../manuals/lamp.txt", 200)
    loser = net[1] "." n[1]; winner = net[2] "." n[2]
    t = 4000 + r(9000); line(t, loser, "/", 200)
    m = split("..%2Fpasswords.txt ..%2Fconfig.txt ..%2F..%2Fpasswords.txt ..%2Fbackup.zip ..%2Foffice.txt ../private/keys.txt %2Fsecret.txt ..%2Fusers.txt", bad, " ")
    for (i = 1; i <= m; i++) manual(t += 4 + r(9), loser, bad[i], 404)
    t = 12000 + r(12000); line(t, winner, "/", 200); manual(t += 12, winner, "lamp.txt", 200)
    manual(t += 40, winner, "%2e%2e%2foffice", 404); manual(t += 25, winner, "%2e%2e%2foffice%2f" taken ".txt", 200)
  }' | sort > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer taken "/srv/site/office/$taken.txt"
