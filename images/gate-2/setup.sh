#!/bin/bash
set -e
cd /srv/site
mkdir -p papers
printf 'The rules of the harbour\n\n1. Slowly: three knots inside.\n2. Nobody washes boats on Sunday.\n3. The cat of the office is called Captain.\n' > papers/rules.txt
printf 'Prices for one day\n\nUp to 8 metres    18 euros\nUp to 12 metres   27 euros\nMore              ask in the office\n' > papers/prices.txt
n() { shuf -i "$1" -n1; }
first=$(n 300-700); id=$first
{
  echo "CREATE TABLE boats (name VARCHAR(80), place VARCHAR(8), private BOOLEAN);"
  echo "CREATE TABLE bookings (id INT PRIMARY KEY, owner VARCHAR(40), boat VARCHAR(80), place VARCHAR(8), days INT, cancelled BOOLEAN DEFAULT FALSE);"
  echo "CREATE TABLE board (id INT AUTO_INCREMENT PRIMARY KEY, author VARCHAR(40), text VARCHAR(2000));"
  echo "INSERT INTO boats VALUES ('Blue Gull', 'A$(n 10-19)', FALSE), ('Queen''s Gull', 'A$(n 20-29)', FALSE), ('Little Wave', 'B$(n 10-19)', FALSE), ('North Star', 'B$(n 20-29)', FALSE), ('Old Pelican', 'C$(n 10-19)', FALSE), ('Silent Heron', 'D$(n 10-49)', TRUE), ('Grey Moon', 'D$(n 50-99)', TRUE);"
  for who in "mia;Blue Gull;A" "leo;Little Wave;B" "sara;Silent Heron;D" "mia;Blue Gull;A" "tom;Grey Moon;D" "leo;Little Wave;B" "nina;North Star;B" "sara;Silent Heron;D" "omar;Old Pelican;C" "mia;Blue Gull;A"; do
    IFS=';' read -r owner boat pier <<< "$who"
    echo "INSERT INTO bookings (id, owner, boat, place, days) VALUES ($id, '$owner', '$boat', '$pier$(n 10-99)', $(n 2-20));"; id=$((id + $(n 1-3)))
  done
  echo "INSERT INTO board (author, text) VALUES ('office', 'The crane is closed on Friday.'), ('leo', 'I sell two oars, and I <3 this harbour.'), ('mia', 'Who has fed the cat today?');"
} > harbour.sql
printf 'mail.server=mail.harbour.example\nmail.password=%s\n' "$(n 100000-999999)" > harbour.conf

# The week of the tests: who asked for what, one line for each request
install -d -o www -g www /var/log/site
who=($(shuf -e ada iker omar nina ruth paul jon eva max sofia luis ines)); last=($(seq 2 250 | shuf -n 60)); net=($(shuf -e 203.0.113 198.51.100 192.0.2))
got=$(shuf -n1 -e harbour.sql harbour.conf App.java)
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v who="${who[*]}" -v pool="${last[*]}" -v nets="${net[*]}" -v got="$got" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-05-%02dT%02d:%02d:%02dZ", h < 24 ? 13 : 14, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, user, page, code) { print clock(t), ip, user, (page ~ /^POST/ ? page : "GET " page), code }
  BEGIN {
    srand(seed); k = split(who, name, " "); split(pool, n, " "); split(nets, net, " ")
    for (i = 2; i <= k; i++) {                                                  # owners: their own bookings, again and again
      ip = net[1 + r(3)] "." n[i]; t = r(29000); own = 300 + i * 9; line(t, ip, "-", "POST /login", 302)
      for (j = 0; j < 4 + r(9); j++) line(t += 6 + r(90), ip, name[i], r(3) ? "/booking?id=" (own + r(3)) : "/bookings", 200)
    }
    for (i = 13; i <= 34; i++) { ip = net[1 + r(3)] "." n[i]; line(r(30000), ip, "-", "/paper?file=" (r(2) ? "rules" : "prices") ".txt", 200); if (r(2)) line(r(30000), ip, "-", "/boats?name=" (r(2) ? "gull" : "star"), 200) }
    desk = net[1] "." n[35]; for (i = 0; i < 46; i++) line(400 + i * 200 + r(90), desk, "office", "/booking?id=" (300 + r(130)), 200)          # it is their work
    curious = net[2] "." n[36]; t = 12000 + r(9000); line(t, curious, "-", "POST /login", 302); b = 320 + r(60)
    for (i = 0; i < 17 + r(8); i++) line(t += 5 + r(9), curious, name[1], "/booking?id=" (b += 1 + r(2)), 200)
    lost = net[3] "." n[37]; for (i = 0; i < 12; i++) line(3000 + i * 1800 + r(60), lost, "-", "/paper?file=map-2019.txt", 404)               # an old link in another website
    one = net[1 + r(3)] "." n[38]; t = 21000 + r(4000); m = split("..%2Fpasswords.txt ..%2Fusers.csv ..%2F..%2Fsite.zip ..%2Fconfig.xml ..%2Fbackup.sql", bad, " ")
    for (i = 1; i <= m; i++) line(t += 9 + r(30), one, "-", "/paper?file=" bad[i], 404)
    line(t += 12, one, "-", "/paper?file=..%2F" got, 200)
  }' | sort -s -k1,1 > /var/log/site/tests.log
chmod 644 /var/log/site/tests.log
lab-answer curious "${who[0]}"
lab-answer left "$got"
