#!/bin/bash
set -e
H=/home/night
port=$(shuf -i 42000-42400 -n1)
echo "$port" > /srv/site/port.txt
lab-answer port "$port"
pw=$(shuf -n1 -e amber cobalt indigo scarlet)-$(shuf -n1 -e falcon heron otter badger)-$(shuf -i 100-999 -n1)
echo "night:$pw" | chpasswd
lab-answer password "$pw"
printf 'night:%s\n' "$pw" | base64 > /srv/site/note.txt
chown root:www /srv/site/*; chmod 640 /srv/site/*

mkdir $H/orders
right=$(shuf -i 1-300 -n1)
for i in $(seq 300); do
  f=$H/orders/$(printf %03d "$i").txt
  if [ "$i" = "$right" ]; then echo "Order $i. $(lab-flag order)" > "$f"
  else echo "Order $i. FLAG{$(od -An -N6 -tx1 /dev/urandom | tr -d ' \n')}" > "$f"; fi
done
cat > $H/README.txt <<T
There are 300 orders and only one is real. The boss gave me its SHA-256:

$(sha256sum "$H/orders/$(printf %03d "$right").txt" | cut -d' ' -f1)

Another thing: something went wrong with a sensor between 02:00 and 02:59.
It is in sensors.log. The rest of the night does not matter.

And I think that keys.txt is not well protected. Have a look, please.
T
mapfile -t s < <(shuf -e wind rain light pressure humidity)
line() { printf '%02d:%02d:%02d %s %s\n' "$1" $((RANDOM % 60)) $((RANDOM % 60)) "$2" "$3"; }
{
  for _ in $(seq 60); do line 2 ERROR "${s[0]}"; done
  for x in "${s[@]:1}"; do for _ in $(seq $((RANDOM % 25 + 5))); do line 2 ERROR "$x"; done; done
  for _ in $(seq 200); do line $((RANDOM % 2 * 2 + 1)) ERROR "${s[1]}"; done
  for _ in $(seq 2000); do line $((RANDOM % 6)) INFO "${s[$((RANDOM % 5))]}"; done
} | sort > $H/sensors.log
lab-answer sensor "${s[0]}"

echo "Main door 7731, safe 4-18-42, alarm 0092" > $H/keys.txt
chown -R night:night $H; chmod 755 $H; chmod 666 $H/keys.txt
ssh-keygen -A >/dev/null
