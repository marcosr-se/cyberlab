#!/bin/bash
set -e
# The products. One of them is not public yet, and its name changes on every start.
secret="$(shuf -n1 -e Aurora Comet Harbour Meridian) lamp, for the summer"
cat > /srv/site/shop.sql <<S
CREATE TABLE products (id INT PRIMARY KEY, name VARCHAR(80), price INT, stock INT, public BOOLEAN);
CREATE TABLE reviews (id INT AUTO_INCREMENT PRIMARY KEY, product INT, text VARCHAR(400));
INSERT INTO products VALUES
  (1, 'Lighthouse keeper''s lamp', 89, 4, TRUE), (2, 'Reading lamp', 35, 12, TRUE), (3, 'Rain gauge', 24, 9, TRUE),
  (4, 'Wind vane', 61, 2, TRUE), (5, 'Barometer', 120, 7, TRUE), (6, 'Sailor''s compass', 45, 1, TRUE),
  (7, 'Battery pack', 18, 30, TRUE), (8, 'Solar panel', 149, 3, TRUE), (9, 'Street lamp', 210, 5, TRUE),
  (10, '$secret', 99, 0, FALSE);
INSERT INTO reviews (product, text) VALUES
  (1, 'My grandfather had one like this.'), (2, 'Good light for studying.'), (3, 'It rains less than I thought.'), (9, 'Very big for my kitchen.');
S
chown root:www /srv/site/shop.sql; chmod 640 /srv/site/shop.sql

# Last night's records: customers, some of them with an honest apostrophe, a robot, somebody who tries, and somebody who gets it.
install -d -o www -g www /var/log/site
touch /var/log/site/sql.log /var/log/site/error.log; chown www:www /var/log/site/*.log
last=($(seq 2 250 | shuf -n 20))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
winner=${net[0]}.${last[0]}; loser=${net[1]}.${last[1]}
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v winner="$winner" -v loser="$loser" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-02-%02dT%02d:%02d:%02dZ", h < 24 ? 9 : 10, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, page, code, method) { print clock(t), ip, "-", method ? method : "GET", page, code }
  function find(t, ip, q, code) { line(t, ip, "/search?q=" q, code) }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    k = split("lamp rain+gauge compass battery solar+panel vane reading barometer street+lamp wind", good, " ")
    h = split("keeper%27s sailor%27s lighthouse+keeper%27s+lamp sailor%27s+compass", honest, " ")
    for (i = 3; i <= 18; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(30000); line(t, ip, "/", 200)
      for (j = 0; j < 1 + r(4); j++) find(t += 6 + r(50), ip, good[1 + r(k)], 200)
      if (i % 3 == 0) { q = honest[1 + r(h)]; find(t += 9, ip, q, 500); find(t += 7, ip, q, 500) }
      line(t += 8 + r(30), ip, "/product?id=" 1 + r(9), 200)
      if (r(4) == 0) line(t += 30, ip, "/review", 302, "POST")
    }
    robot = net[1 + r(3)] "." n[19]; t = r(9000); line(t, robot, "/", 200)
    for (i = 1; i <= 9; i++) line(t += 60, robot, "/product?id=" i, 200)
    find(t += 60, robot, "lamp+--+best+price", 200); line(t += 60, robot, "/products?sort=name", 200); line(t += 60, robot, "/products?sort=price", 200)
    t = 5000 + r(9000); line(t, loser, "/", 200)
    m = split("%27 %27%27%27 lamp%27 %27+OR+1%3D1 %27%29 lamp%27+AND lamp%27+-+- %27%3B", bad, " ")
    for (i = 1; i <= m; i++) find(t += 5 + r(20), loser, bad[i], 500)
    t = 12000 + r(12000); line(t, winner, "/", 200); find(t += 9, winner, "lamp", 200); find(t += 14, winner, "lamp%27", 500); find(t += 31, winner, "lamp%27+OR", 500)
    find(t += 44, winner, "%25%27+OR+1%3D1+--+", 200); line(t += 20, winner, "/product?id=10", 404)
  }' | sort > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer winner "$winner"
