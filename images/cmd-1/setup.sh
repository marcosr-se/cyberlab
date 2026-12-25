#!/bin/bash
set -e
cat > /srv/site/label <<'L'
#!/bin/bash
# label [-u] [-c COPIES] [--] TEXT     makes a label. -u: in capital letters. After -- there are no more options.
copies=1; capitals=
while [ $# -gt 0 ]; do
  case $1 in
    --) shift; break ;;
    -u) capitals=1; shift ;;
    -c) copies=$2; shift 2 ;;
    -*) echo "label: I do not know the option $1" >&2; exit 2 ;;
    *) break ;;
  esac
done
text="$*"
[ -z "$capitals" ] || text=$(printf '%s' "$text" | tr a-z A-Z)
line=$(printf '%s' "$text" | sed 's/./-/g')
for ((i = 0; i < copies && i < 9; i++)); do printf '+-%s-+\n| %s |\n+-%s-+\n' "$line" "$text" "$line"; done
L
chmod 755 /srv/site/label
cat > /srv/site/stock.csv <<'C'
Reading lamp; 12
Street lamp; 5
Lamp for tents, 1.5 V; 8
Rain gauge; 9
Wind vane; 2
Barometer; 7
Compass; 1
Battery pack; 30
C
mkdir -p /srv/orders
for f in january february march; do echo "Orders of $f. Names, addresses and telephones of our customers." > /srv/orders/$f.csv; done
chmod 755 /srv/orders; chmod 644 /srv/orders/*

# Last night, twice: the pages that people asked for, and the programs that the machine started.
install -d -o www -g www /var/log/site
taken=$(shuf -n1 -e january february march)
last=($(seq 2 250 | shuf -n 20))
net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" -v taken="$taken" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-03-%02dT%02d:%02d:%02dZ", h < 24 ? 2 : 3, h % 24, int(t / 60) % 60, t % 60) }
  function page(t, ip, what) { print clock(t), ip, "-", "GET", what, 200 > "/var/log/site/last-night.log" }
  function start(t, user, parent, command) { print clock(t), user, parent, "->", command > "/var/log/site/programs.log" }
  function label(t, ip, sent, first) { page(t, ip, "/label?name=" sent); start(t, "www", "java", "sh -c"); start(t, "www", "sh", "./label " first) }
  function stock(t, ip, sent, what) { page(t, ip, "/stock?what=" sent); start(t, "www", "java", "sh -c"); start(t, "www", "sh", "grep -i " what " stock.csv") }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " ")
    k = split("Ada Omar Mia Leo Sara Tom Nina Iker", names, " "); g = split("lamp compass battery vane barometer rain", things, " ")
    split("Fox+%26+Sons Salt+%26+Pepper Lamps+%26+Co Day+%26+Night", pairs, " "); split("Fox Salt Lamps Day", firsts, " ")
    for (i = 2; i <= 19; i++) {
      ip = net[1 + r(3)] "." n[i]; t = r(30000); page(t, ip, "/")
      for (j = 0; j < 1 + r(3); j++) { x = names[1 + r(k)]; label(t += 12 + r(50), ip, x, x) }
      if (i % 2) { x = things[1 + r(g)]; stock(t += 20, ip, x, x) }
      if (i % 4 == 0) { x = 1 + r(4); label(t += 20, ip, pairs[x], firsts[x]) }
    }
    for (h = 0; h < 9; h++) { start(h * 3600 + 300, "root", "cron", "tidy-up /tmp/labels"); if (h % 3 == 1) start(h * 3600 + 1200, "root", "cron", "cat /srv/orders/january.csv /srv/orders/february.csv /srv/orders/march.csv") }
    ip = net[1] "." n[1]; t = 9000 + r(15000); page(t, ip, "/"); label(t += 20, ip, "Ada", "Ada")
    label(t += 40, ip, "Ada%3B+id", "Ada"); start(t, "www", "sh", "id")
    label(t += 35, ip, "Ada%3B+ls+%2Fsrv%2Forders", "Ada"); start(t, "www", "sh", "ls /srv/orders")
    label(t += 50, ip, "Ada%3B+cat+%2Fsrv%2Forders%2F" taken ".csv", "Ada"); start(t, "www", "sh", "cat /srv/orders/" taken ".csv")
  }'
for f in last-night programs; do sort -s -k1,1 -o /var/log/site/$f.log /var/log/site/$f.log; chmod 644 /var/log/site/$f.log; done
lab-answer taken "/srv/orders/$taken.csv"
