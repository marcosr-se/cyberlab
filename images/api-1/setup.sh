#!/bin/bash
set -e
n() { echo $((${1%-*} + (RANDOM * 32768 + RANDOM) % (${1#*-} - ${1%-*} + 1))); }
cd /srv/site
people=(lola ada iker omar nina ruth paul jon eva max sofia luis hugo carla noa bruno)
cities=(Vigo Bilbao Cadiz Gijon Malaga Santander); drivers=(Dario Marc Teo Vera)
states=("on its way" delivered "in the workshop"); fields=(city name city,name)
key() { od -An -N12 -tx1 /dev/urandom | tr -d ' \n'; }
echo "key,customer" > keys.csv; echo "customer,name,city,discount" > customers.csv
for p in "${people[@]}"; do
  k=$(key); echo "$k,$p" >> keys.csv; [ "$p" = lola ] && { mkdir -p /root/files; echo "$k" > /root/files/lola.key; }
  echo "$p,$(echo "${p:0:1}" | tr a-z A-Z)${p:1},${cities[$((RANDOM % 6))]},0" >> customers.csv
done
echo "number,customer,what,price,cost,status,courier,phone" > orders.csv
cost=$(n 6-17)
for i in $(seq 1001 1090); do
  case $((RANDOM % 3)) in 0) what="ship lamp"; price=35 ;; 1) what="brass compass"; price=20 ;; 2) what=barometer; price=48 ;; esac
  who=${people[$((1 + RANDOM % 15))]}; c=$((price / 2 - RANDOM % 5)); [ "$i" = 1042 ] && { who=lola; what="ship lamp"; price=35; c=$cost; }; by=${drivers[$((RANDOM % 4))]}; [ "$i" = 1042 ] && by=Dario
  echo "$i,$who,$what,$price,$c,${states[$((RANDOM % 3))]},$by,6$(n 10000000-99999999)" >> orders.csv
done
chown www keys.csv customers.csv orders.csv; chmod 600 keys.csv
lab-answer cost "$cost"

# What the app has asked for last night
o=($(shuf -e "${people[@]:1}")); walker=${o[0]}; gift=${o[1]}; olds=("${o[@]:2:$(n 2-6)}")
out=$(mktemp); t=$((19 * 3600)); add() { printf '%02d:%02d:%02d %s %s %s %s %s\n' $((t / 3600)) $((t / 60 % 60)) $((t % 60)) "$@" >> "$out"; }
at=$(n 12-30); seen=0; num=$(n 1003-1012); turn=0
mine() { local l; l=$(grep ",$1," orders.csv | shuf -n1 | cut -d, -f1); echo "${l:-1042}"; }
for i in $(seq 1 70); do
  t=$((t + $(n 60-190))); p=${o[$((1 + RANDOM % 14))]}
  case $((RANDOM % 4)) in
    0) add "$p" GET /api/v2/me - 200 ;;
    1) add "$p" PATCH /api/v2/me "${fields[$((RANDOM % 3))]}" 200 ;;
    *) add "$p" GET "/api/v2/orders/$(mine "$p")" - 200 ;;
  esac
  if [ $((i % 9)) = 0 ]; then p=${olds[$((turn % ${#olds[@]}))]}; turn=$((turn + 1)); t=$((t + 7)); add "$p" GET "/api/v1/orders/$(mine "$p")" - 200; fi
  if [ "$i" = 33 ]; then t=$((t + 21)); add "$gift" GET /api/v2/me - 200; t=$((t + 40)); add "$gift" PATCH /api/v2/me city,discount 200; fi
  if [ "$i" = "$at" ]; then
    for _ in $(seq "$(n 34-58)"); do
      t=$((t + $(n 1-3))); num=$((num + 1)); l=$(grep "^$num," orders.csv | cut -d, -f2)
      if [ "$l" = "$walker" ]; then continue; elif [ $((RANDOM % 9)) = 0 ]; then add "$walker" GET "/api/v1/orders/$((num + 4000))" - 404
      else add "$walker" GET "/api/v1/orders/$num" - 200; seen=$((seen + 1)); fi
    done
  fi
done
mkdir -p /var/log/site; cp "$out" /var/log/site/calls.log; chmod 644 /var/log/site/calls.log; rm "$out"
lab-answer old "$((${#olds[@]} < turn ? ${#olds[@]} : turn))"
lab-answer walker "$walker"
lab-answer seen "$seen"
lab-answer gift "$gift"
