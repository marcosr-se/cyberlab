#!/bin/bash
set -e
cd /srv/site; mkdir -p public/photos public/manuals public/staff public/.git; cd public
while read -r name data; do [ "$name" = dog ] || echo "$data" | base64 -d > "photos/$name.png"; done < /lab/pictures.txt
page() { printf '<!doctype html>\n<html lang="en">\n<meta charset="utf-8">\n<title>%s</title>\n<link rel="stylesheet" href="/style.css">\n<h1>%s</h1>\n%s\n</html>\n' "$1" "$1" "$2"; }
page "Lantern Supplies" '<p><img src="/photos/lamp.png" alt=""></p>
<p><a href="/lamps.html">Our lamps</a> &middot; <a href="/tools.html">Tools for the sea</a> &middot; <a href="/contact.html">Where we are</a></p>' > index.html
page "Our lamps" '<p>Reading lamp, 35 euros. <a href="/manuals/lamp.txt">Manual</a></p>
<p><a href="/">Home</a></p>' > lamps.html
page "Tools for the sea" '<p><img src="/photos/compass.png" alt=""> <img src="/photos/barometer.png" alt=""></p>
<p><a href="/manuals/compass.txt">Manual of the compass</a> &middot; <a href="/">Home</a></p>' > tools.html
page "Where we are" '<p>Harbour street 4, from ten to eight.</p>
<p><a href="/">Home</a></p>' > contact.html
echo 'Put it on something flat, and press the button.' > manuals/lamp.txt; echo 'The red end looks to the north.' > manuals/compass.txt
printf 'User-agent: *\nDisallow: /staff/\n' > robots.txt

# What nobody remembers
n() { shuf -i "$1" -n1; }
page "Orders of the week" "<p>Mia, Harbour street 4, a compass. Leo, Mill road 12, $(n 2-9) lamps.</p>" > staff/orders.html
printf '[core]\n\tbare = false\n[remote "origin"]\n\turl = https://nina:%s@git.lantern.example/shop\n' "$(n 100000-999999)" > .git/config
page "Lantern Supplies" '<p>The old page of the shop.</p>' > index.html.old
extra=(notes.txt prices-2028.csv customers.csv shop.sql test.html lamps.html~ photos/party.jpg manuals/draft.txt)
some=($(shuf -e "${extra[@]}" | head -$(n 4-7)))
for f in "${some[@]}"; do
  case $f in
    notes.txt) echo "Change the password of the alarm. Now it is $(n 1000-9999)." ;;
    prices-2028.csv) echo "Reading lamp;$(n 36-44);from January. Do not say anything yet" ;;
    customers.csv) echo "Mia;Harbour street 4;600 $(n 100000-999999)" ;;
    shop.sql) echo "INSERT INTO customers VALUES (1, 'Mia', 'Harbour street 4');" ;;
    *) echo "Something that somebody left here." ;;
  esac > "$f"
done
forgotten=(staff/orders.html .git/config index.html.old "${some[@]}")
printf '%s\n' "${forgotten[@]}" > /srv/.forgotten; chmod 600 /srv/.forgotten
lab-answer orphans "${#forgotten[@]}"

# Last night's records: customers, a photo that is broken, and somebody who brings a list of names.
install -d -o www -g www /var/log/site
found=$(shuf -n1 -e notes.txt customers.csv shop.sql prices-2028.csv)
last=($(seq 2 250 | shuf -n 26))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v found="$found" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-03-%02dT%02d:%02d:%02dZ", h < 24 ? 23 : 24, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, page, code) { print clock(t), ip, "-", "GET", page, code }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    k = split("/lamps.html /tools.html /contact.html /manuals/lamp.txt /manuals/compass.txt /photos/lamp.png /photos/compass.png", good, " ")
    for (i = 4; i <= 26; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(30000); line(t, ip, "/", 200)
      for (j = 0; j < 1 + r(4); j++) line(t += 9 + r(60), ip, good[1 + r(k)], 200)
      if (i % 5 == 0) line(t += 9, ip, "/lamp.html", 404)
    }
    old = net[1] "." n[1]; for (i = 0; i < 48; i++) line(900 + i * 600 + r(60), old, "/photos/logo-2019.png", 404)      # another website still uses that photo
    engine = net[2] "." n[2]; t = r(9000); line(t, engine, "/robots.txt", 200); line(t += 2, engine, "/", 200); for (i = 1; i <= k; i++) line(t += 5, engine, good[i], 200)
    one = net[3] "." n[3]; t = 11000 + r(12000)
    m = split("/admin /login /backup.zip /backup.sql /test /old /config /db.sql /dump.sql /users /private /secret /upload /api /console /phpinfo.php /wp-admin /server-status /.env /.svn /data.csv /export.csv /passwords.txt /todo.txt /readme.txt /shop.zip /site.zip /tmp /dev /beta /stats", words, " ")
    at = 1 + r(m); for (i = 1; i <= m; i++) { line(t += r(2), one, words[i], 404); if (i == at) line(t, one, "/" found, 200) }
  }' | sort -s -k1,1 > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer found "$found"
