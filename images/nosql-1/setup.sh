#!/bin/bash
set -e
n() { echo $((${1%-*} + (RANDOM * 32768 + RANDOM) % (${1#*-} - ${1%-*} + 1))); }
list() { echo "["; sed '$!s/$/,/'; echo "]"; }                      # from one object in each line to a list in JSON
cd /srv/site
drawer=$(n 1000-9999)
for p in ada leo vera nina tom; do d=$(n 1000-9999); [ "$p" = ada ] && d=$drawer; echo "{\"name\":\"$p\",\"code\":\"$(n 1000-9999)\",\"drawer\":$d}"; done | list > staff.json
lab-answer drawer "$drawer"
mkdir -p /root/files
printf '{"name":"leo","code":"%s"}\n' "$(grep '"leo"' staff.json | grep -o 'code":"[0-9]*' | cut -d'"' -f3)" > /root/files/leo.json

# The customers, what they have bought and what they think of it
people=(lola ada-m iker omar ruth paul jon eva max sofia luis hugo carla noa bruno)
cities=(Vigo Bilbao Cadiz Gijon Malaga Santander); drivers=(Dario Marc Teo Olga)
key() { od -An -N12 -tx1 /dev/urandom | tr -d ' \n'; }
echo "key,customer" > keys.csv; : > c
for p in "${people[@]}"; do
  k=$(key); echo "$k,$p" >> keys.csv; [ "$p" = lola ] && echo "$k" > /root/files/lola.key
  name=${p%-m}; echo "{\"id\":\"$p\",\"name\":\"$(echo "${name:0:1}" | tr a-z A-Z)${name:1}\",\"city\":\"${cities[$((RANDOM % 6))]}\",\"phone\":\"6$(n 10000000-99999999)\"}" >> c
done
list < c > customers.json; rm c
note=$(shuf -n1 -e margin workshopCost supplierPrice realCost lowestPrice); sed -i "s/NOTE: Int/$note: Int/" App.java
lab-answer field "$note"
for i in $(seq 1001 1090); do
  case $((RANDOM % 3)) in 0) what="ship lamp"; price=35 ;; 1) what="brass compass"; price=20 ;; 2) what=barometer; price=48 ;; esac
  who=${people[$((1 + RANDOM % 14))]}; [ "$i" = 1042 ] && { who=lola; what="ship lamp"; price=35; }
  echo "{\"number\":$i,\"customer\":\"$who\",\"what\":\"$what\",\"price\":$price,\"courier\":\"${drivers[$((RANDOM % 4))]}\",\"$note\":$((price / 2 - RANDOM % 5))}"
done | list > orders.json
printf '%s\n' '{"name":"ship lamp","price":35}' '{"name":"brass compass","price":20}' '{"name":"barometer","price":48}' '{"name":"pocket lamp","price":12}' | list > products.json
w=($(shuf -e "${people[@]:1}"))
{ echo "{\"product\":\"ship lamp\",\"stars\":5,\"text\":\"It lights the whole boat.\",\"by\":\"${w[0]}\"}"
  echo "{\"product\":\"ship lamp\",\"stars\":4,\"text\":\"Beautiful. The box was not.\",\"by\":\"${w[1]}\"}"
  echo "{\"product\":\"barometer\",\"stars\":5,\"text\":\"It knew about the storm before me.\",\"by\":\"${w[2]}\"}"
  echo "{\"product\":\"brass compass\",\"stars\":3,\"text\":\"It says that north is in my kitchen.\",\"by\":\"${w[3]}\"}"; } | list > reviews.json
lab-answer phone "$(grep "\"id\":\"${w[2]}\"" customers.json | grep -o 'phone":"[0-9]*' | cut -d'"' -f3)"
c=($(shuf -i 100-999 -n 3)); for i in 0 1 2; do echo "{\"code\":\"LAMP-${c[$i]}\",\"percent\":$((10 + i * 15))}"; done | list > coupons.json
chown www keys.csv ./*.json; chmod 600 keys.csv staff.json customers.json orders.json coupons.json

# Last night: only the shape of each request
install -d -o www -g www /var/log/site
last=($(seq 2 250 | shuf -n 45)); net=($(shuf -e 203.0.113 198.51.100 192.0.2))
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${last[*]}" -v nets="${net[*]}" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-07-%02dT%02d:%02d:%02dZ", h < 24 ? 1 : 2, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, ip, door, shape, code) { print clock(t), ip, door, shape, code }
  function who(i) { return net[1 + r(3)] "." n[i] }
  BEGIN {
    srand(seed); split(pool, n, " "); split(nets, net, " "); text = "name:text,code:text"
    k = split("fields:2,depth:2 fields:5,depth:2 fields:6,depth:3 fields:9,depth:3 fields:12,depth:4", app, " ")
    for (i = 10; i <= 40; i++) { ip = who(i); t = r(30000); for (j = 0; j < 1 + r(4); j++) line(t += 5 + r(60), ip, "/graphql", app[1 + r(k)], 200) }
    for (i = 4; i <= 9; i++) { ip = who(i); t = r(30000); if (r(3) == 0) line(t, ip, "/login", text, 401); line(t += 8, ip, "/login", text, 200) }
    ip = who(41); t = r(28000); for (j = 0; j < 40 + r(20); j++) line(t += 4 + r(9), ip, "/graphql", app[1 + r(2)], 200)            # an app that asks all the time if there is something new
    ip = who(42); t = r(30000); line(t, ip, "/graphql", "fields:" 61 + r(35) ",depth:3", 200)                                      # a customer with a lot of orders
    ip = who(43); t = r(30000); for (j = 0; j < 3; j++) line(t += 6 + r(5), ip, "/login", "name:text,code:number", 401)             # an old tablet
    ip = who(44); t = r(30000); for (j = 0; j < 2; j++) line(t += 9 + r(9), ip, "/login", "name:text,code:object", 401)             # it did not work
    in_ = who(1); t = 9000 + r(9000); line(t, in_, "/login", text, 401); line(t += 21, in_, "/login", "name:text,code:object", 401); line(t += 14, in_, "/login", "name:text,code:object", 200)
    many = who(2); t = 7000 + r(14000); line(t, many, "/graphql", app[1], 200); line(t += 50, many, "/graphql", "fields:" 201 + r(180) ",depth:1", 200)
    print in_, many > "/dev/stderr"
  }' 2> /tmp/two | sort -s -k1,1 > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer object "$(cut -d' ' -f1 /tmp/two)"
lab-answer many "$(cut -d' ' -f2 /tmp/two)"; rm -f /tmp/two
