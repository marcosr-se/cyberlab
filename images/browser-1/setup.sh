#!/bin/bash
set -e
n() { echo $((${1%-*} + (RANDOM * 32768 + RANDOM) % (${1#*-} - ${1%-*} + 1))); }
key() { od -An -N12 -tx1 /dev/urandom | tr -d ' \n'; }
cd /srv/site
people=(mia ada iker omar nina ruth paul jon eva max sofia luis hugo carla noa bruno)
cities=(Vigo Bilbao Cadiz Gijon Malaga Santander); things=("ship lamp" "brass compass" barometer "pocket lamp"); states=("on its way" delivered "in the workshop")
echo "customer,name,points,city,phone,session,token" > customers.csv; echo "number,customer,what,state" > orders.csv
i=1041
for p in "${people[@]}"; do
  points=$(($(n 4-30) * 50)); [ "$p" = mia ] && points=1000; phone=6$(n 10000000-99999999); i=$((i + 1))
  echo "$p,$(echo "${p:0:1}" | tr a-z A-Z)${p:1},$points,${cities[$((RANDOM % 6))]},$phone,$(key),$(key)" >> customers.csv
  echo "$i,$p,${things[$((RANDOM % 4))]},${states[$((RANDOM % 3))]}" >> orders.csv
done
lab-answer phone "$(grep '^mia,' customers.csv | cut -d, -f5)"
chown www ./*.csv; chmod 600 ./*.csv

# Last night, with the rule of before: a name that ENDS in lantern.example, and the magazine
install -d -o www -g www /var/log/site
bad=https://$(shuf -n1 -e prizes-lantern win-a-lantern golden-lantern free-lantern).example
loud=https://$(shuf -n1 -e lamp-deals cheap-lamps lamps-today).example
order=($(seq 1 40 | shuf)); many=$(n 6-13)
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v pool="${order[*]}" -v bad="$bad" -v loud="$loud" -v many="$many" '
  function r(n) { return int(rand() * n) }
  function clock(t,  h) { h = 18 + int(t / 3600); return sprintf("2027-07-%02dT%02d:%02d:%02dZ", h < 24 ? 8 : 9, h % 24, int(t / 60) % 60, t % 60) }
  function line(t, who, verb, origin, may) { print clock(t), who, verb, "/me", origin, may }
  BEGIN {
    srand(seed); split(pool, o, " ")
    k = split("ada iker omar nina ruth paul jon eva max sofia luis ines hugo carla dario noa alba bruno teo olga marc lola ivan gala rita saul elsa nico pablo clara julia hector irene mario sonia adrian laura diego silvia raul", w, " ")
    shop = "https://lantern.example"; phone = "https://m.lantern.example"; paper = "https://magazine.example"
    for (i = 1; i <= k; i++) {
      t = r(29000); c = r(3)
      if (c == 0) line(t, w[i], "GET", "-", "-")
      if (c == 1) line(t, w[i], "GET", phone, "yes")
      if (c == 2) line(t, w[i], "GET", paper, "yes")
      if (i % 9 == 0) { line(t += 40 + r(60), w[i], "OPTIONS", phone, "yes"); line(t += 1, w[i], "PATCH", phone, "yes") }
      if (i % 11 == 0) line(t += 40 + r(60), w[i], "PATCH", shop, "yes")
    }
    for (i = 1; i <= many; i++) { t = r(29000); line(t, w[o[i]], "GET", bad, "yes"); if (i % 3 == 1) line(t + 9 + r(50), w[o[i]], "GET", bad, "yes") }
    for (i = many + 1; i <= many + 2 + r(3); i++) line(r(29000), w[o[i]], "OPTIONS", bad, "yes")                  # it asked, and it read nothing
    for (i = 16; i <= 36; i++) line(r(29000), w[o[i]], "GET", loud, "no")
    for (i = 37; i <= 39; i++) line(r(29000), w[o[i]], "GET", i == 38 ? "null" : "https://lantern.example.gifts.example", "no")
  }' | sort > /var/log/site/readers.log
chmod 644 /var/log/site/readers.log
lab-answer foreign "$bad"
lab-answer people "$many"
