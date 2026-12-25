#!/bin/bash
set -e
n() { shuf -i "$1" -n1; }
cd /srv/site
mkdir -p /root/files
shuf /lab/words.txt > /root/files/words.txt
line=$(n 40-130); sed -n "${line}p" /root/files/words.txt > secret.txt
chown www secret.txt; chmod 600 secret.txt
echo "$(n 1200-3900) euros, in $(n 31-79) sales." > takings.txt
number=$(n 1000-9999)
java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Card secret.txt '{"alg":"HS256"}' "{\"card\":$number,\"name\":\"paul\",\"role\":\"boss\"}" > /root/files/paul.card
lab-answer number "$number"
lab-answer line "$line"

# Last night: who has come in, with which card, and from where
staff=($(shuf -e ruth iker sara omar nina leo)); cards=($(shuf -i 1000-9999 -n6)); pages=(/stock /hours /notes)
homes=($(shuf -i 11-99 -n6)); streets=($(shuf -i 100-240 -n6))
out=$(mktemp); t=$((20 * 3600)); add() { printf '%02d:%02d:%02d %s %s %s %s %s %s\n' $((t / 3600)) $((t / 60 % 60)) $((t % 60)) "$@" >> "$out"; }
page() { [ "$1" = ruth ] && [ $((RANDOM % 2)) = 0 ] && echo /takings || echo "${pages[$((RANDOM % 3))]}"; }      # the takings are for the boss
thief=203.0.113.$(n 10-99); forger=198.51.100.$(n 100-240); mask=${staff[$(n 0-5)]}; way=$(shuf -n1 -e none None NONE nOnE)
for turn in $(seq 0 59); do
  t=$((t + $(n 60-200))); i=$((RANDOM % 6)); a=192.0.2.${homes[$i]}
  [ $i -lt 2 ] && [ $turn -gt 27 ] && a=198.51.100.${streets[$i]}          # from home to the telephone, and they do not go back
  add "$a" HS256 "${cards[$i]}" "${staff[$i]}" "$(page "${staff[$i]}")" 200
  if [ $turn -gt 15 ] && [ $((turn % 3)) = 0 ]; then                       # the same card, in two hands
    t=$((t + $(n 5-40))); add "$thief" HS256 "${cards[5]}" "${staff[5]}" "$(page "${staff[5]}")" 200
    t=$((t + $(n 5-40))); add "192.0.2.${homes[5]}" HS256 "${cards[5]}" "${staff[5]}" "$(page "${staff[5]}")" 200
  fi
  case $turn in
    22 | 23) t=$((t + 9)); add "$forger" HS256 1 "$mask" /takings 401 ;;
    24 | 25 | 31) t=$((t + 9)); add "$forger" "$way" 1 "$mask" /takings 200 ;;
    40) add "192.0.2.${homes[3]}" HS256 "${cards[3]}" "${staff[3]}" /stock 401 ;;
  esac
done
mkdir -p /var/log/site; cp "$out" /var/log/site/cards.log; chmod 644 /var/log/site/cards.log; rm "$out"
lab-answer forger "$forger"
lab-answer stolen "${cards[5]}"
