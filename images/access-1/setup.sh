#!/bin/bash
set -e
D=/srv/site/invoices.csv
users=(mia leo sara tom nina omar)
first=$(shuf -i 1100-4900 -n1)
flag=$(lab-flag invoice)
secret=$(shuf -i 5-38 -n1)
owners=(); mine=()
for i in $(seq 0 39); do
  o=${users[$((RANDOM % 6))]}
  # Mia always has some of the first ones, so the range is easy to imagine
  case $i in 2|4|11) o=mia;; esac
  [ "$i" = "$secret" ] && o=omar
  owners+=("$o")
done
for i in $(seq 0 39); do
  what=$(shuf -n1 -e "Rain gauge" "Wind vane" "Barometer" "Solar panel" "Battery pack" "Thermometer")
  [ "$i" = "$secret" ] && what="Private order. $flag"
  echo "$((first + i));${owners[$i]};$what;$(shuf -i 20-900 -n1)"
done > $D
chown root:www $D; chmod 640 $D

# Last night's records: normal customers, one who reloads a lot, and one who reads everything.
install -d -o www -g www /var/log/site
thief=$(shuf -n1 -e leo sara tom nina)
busy=$(shuf -n1 -e $(printf '%s\n' leo sara tom nina | grep -v "$thief"))
ip() { local n=20 u; for u in "${users[@]}"; do n=$((n + 7)); [ "$u" != "$1" ] || echo 10.20.0.$n; done; }
own() { awk -F';' -v u="$1" '$2 == u { print $1 }' $D; }
line() { echo "$1 $(ip "$2") $2 GET $3 200"; }
clock() { printf '2026-12-23T%02d:%02d:%02dZ' $((18 + $1 / 3600)) $(($1 / 60 % 60)) $(($1 % 60)); }
{
  for u in "${users[@]}"; do
    for _ in 1 2 3 4; do
      t=$((RANDOM % 18000)); line "$(clock $t)" "$u" /invoices
      id=$(own "$u" | shuf -n1); [ -n "$id" ] && line "$(clock $((t + 9)))" "$u" "/invoice?id=$id"
    done
  done
  id=$(own "$busy" | head -1); [ -n "$id" ] || id=$first
  for k in $(seq 70); do line "$(clock $((3000 + k * 45)))" "$busy" "/invoice?id=$id"; done
  t=$((9000 + RANDOM % 4000))
  for i in $(seq 0 39); do line "$(clock $((t + i * 2)))" "$thief" "/invoice?id=$((first + i))"; done
} | sort > /var/log/site/last-night.log
chmod 644 /var/log/site/last-night.log
lab-answer thief "$thief"
