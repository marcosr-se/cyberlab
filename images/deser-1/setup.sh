#!/bin/bash
set -e
n() { shuf -i "$1" -n1; }
make() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Make "$@"; }
echo "Welcome! New lamps have arrived." > /srv/site/window.txt; echo "Open from ten to eight." > /srv/site/hours.txt; chown www /srv/site/window.txt /srv/site/hours.txt
mkdir -p /root/files /srv/received
percent=$(n 11-49)
make notice "SALES: $percent% less in everything. (Do not put it in the window before Monday!)" > /root/files/monday.sav
make order lamp 2 35 > /root/files/mia.sav
lab-answer percent "$percent"

# What the customers have opened last week
who=($(shuf -e ada iker omar nina ruth paul jon eva max sofia luis ines hugo carla dario noa alba bruno teo vera olga marc lola ivan)); i=0
house=$(shuf -n1 -e lamp-lottery cheap-lanterns light-for-less all-the-lamps)-$(n 10-99).example
for w in "${who[@]}"; do
  f=/srv/received/$w.sav
  case $i in
    0) make notice "This shop has moved. Buy now in http://$house" > "$f" ;;
    1) echo "I cannot find my file, can you help me?" > "$f" ;;
    *) make order "$(shuf -n1 -e lamp compass barometer)" "$(n 1-9)" 35 > "$f" ;;
  esac
  i=$((i + 1))
done
lab-answer customer "${who[0]}"
lab-answer house "$house"
