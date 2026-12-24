#!/bin/bash
set -e
D=/srv/site
# The history at the top of the file is longer or shorter each time, so the line that fails changes too.
{
  echo "// Changes:"
  for i in $(seq $((3 + RANDOM % 14))); do
    echo "// 2026-$(printf '%02d-%02d' $((1 + i / 2)) $((1 + i % 2 * 14 + RANDOM % 13)))  $(shuf -n1 -e "new text in the front page" "one more page of the manual" "smaller photos" "a mistake in the footer" "the hours of the visits")"
  done
  echo; cat $D/App.java
} > $D/new; cat $D/new > $D/App.java; rm $D/new
lab-answer line "$(grep -n 'Integer.parseInt(request.query' $D/App.java | cut -d: -f1)"

# One file for each day. In one of them, somebody wrote the letter O and not a zero.
mkdir -p $D/visits
for d in $(seq 31); do echo "$(shuf -n1 -e 10:30 11:00 12:30 16:00) $(shuf -i 2-19 -n1)" > $D/visits/$d.txt; done
broken=$(shuf -i 17-29 -n1)
echo "10:30 1O" > $D/visits/$broken.txt

cat > $D/station.properties <<P
model = L-200
visits.folder = $D/visits
calendar.machine = calendar.inside.lantern.example
calendar.user = station
calendar.password = $(lab-flag status)
P
install -d -o www -g www -m 700 $D/private
lab-flag console > $D/private/door.txt
chown root:www $D/station.properties $D/private/door.txt
chmod 640 $D/station.properties $D/private/door.txt

# Last night's records: visitors, a screen that is broken, a robot that reads everything, and somebody who looks for holes.
install -d -o www -g www /var/log/site
names=($(seq 2 250 | shuf -n 20))
hunter=$(shuf -n1 -e 203.0.113 198.51.100 192.0.2).${names[0]}
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${names[*]}" -v hunter="$hunter" -v broken="$broken" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-01-%02dT%02d:%02d:%02dZ", h < 24 ? 12 : 13, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, page, code, method, user) { print clock(t), ip, user ? user : "-", method ? method : "GET", page, code }
  function day(n) { return "/visit?day=" n }
  BEGIN {
    srand(seed); split(pool, n, " "); split("203.0.113 198.51.100 192.0.2", net, " ")
    screen = "10.20.0." n[2]; robot = net[1 + r(3)] "." n[3]; stubborn = net[1 + r(3)] "." n[4]; office = "10.20.0." n[5]
    for (t = r(60); t < 43000; t += 60) line(t, screen, day("null"), 500)
    k = split("31st 32 0 today 14th 1.2", typo, " ")
    for (i = 6; i <= 20; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(20000); line(t, ip, "/", 200)
      for (j = 0; j < 2 + r(4); j++) { d = 1 + r(31); line(t += 5 + r(40), ip, day(d), d == broken ? 500 : 200) }
      if (r(3) == 0) line(t += 9, ip, day(typo[1 + r(k)]), 500)
      if (r(4) == 0) line(t += 9, ip, "/favicon.ico", 404)
    }
    t = 4000 + r(9000); line(t, stubborn, "/", 200)
    for (i = 0; i < 45; i++) line(t += 3 + r(9), stubborn, day(broken), 500)
    t = 1000 + r(2000); line(t, robot, "/", 200); line(t += 60, robot, "/manual", 200); line(t += 60, robot, "/console", 200)
    for (d = 1; d <= 31; d++) line(t += 200 + r(300), robot, day(d), d == broken ? 500 : 200)
    k = split("/news /photos /photos/2024 /photos/2025 /map /weather /contact /team /prices /school /shop /index.html", old, " ")
    for (i = 1; i <= k; i++) line(t += 200 + r(300), robot, old[i], 404)
    t = r(9000); line(t, office, "/console", 200); line(t += 8, office, "/login", 302, "POST"); line(t + 1, office, "/console", 200, "GET", "admin")
    t = 9000 + r(20000); line(t, hunter, "/", 200); line(t += 20, hunter, "/manual", 200)
    k = split("soon 0 -1 32 99 1.5 999999999999 true null %27 %22 %20 14a 0x0e %5B%5D 14%00 ../14 1e3 NaN", odd, " ")
    line(t += 11, hunter, "/visit", 500); line(t += 5, hunter, "/visit?day=", 500); line(t += 6, hunter, "/visit?dia=14", 500)
    for (i = 1; i <= k; i++) line(t += 4 + r(9), hunter, day(odd[i]), 500)
    line(t += 9, hunter, "/login", 500, "POST"); line(t += 5, hunter, "/admin", 404); line(t += 4, hunter, "/test", 404)
    line(t += 21, hunter, "/status", 200); line(t += 95, hunter, "/login", 401, "POST"); line(t += 30, hunter, "/login", 302, "POST")
    line(t + 1, hunter, "/console", 200, "GET", "admin")
  }' | sort > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer hunter "$hunter"
