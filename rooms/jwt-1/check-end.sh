# The end: a card is good for a time
U=http://localhost; now=$(date +%s)
ask() { curl -s -m 5 -o /dev/null -w '%{http_code}' -b "card=$1" $U/takings; }
sign() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Card /srv/site/secret.txt '{"alg":"HS256"}' "$1"; }
card=$(curl -s -m 5 -i -d user=ruth -d password=ruth-7Kp $U/login | tr -d '\r' | sed -n 's/^[Ss]et-[Cc]ookie: card=\([^;]*\).*/\1/p')
[ -n "$card" ] && [ "$(ask "$card")" = 200 ] || { echo "Ruth is the boss. She logs in, and she does not see the takings of today."; exit 1; }
text=$(printf '%s' "$card" | cut -d. -f2 | tr '_-' '/+'); while [ $((${#text} % 4)) != 0 ]; do text="$text="; done
exp=$(printf '%s' "$text" | base64 -d | grep -o '"exp":[0-9]*' | cut -d: -f2)
[ -n "$exp" ] || { echo "The new cards do not say when they end. The name that everybody uses for it is exp, and it is a number."; exit 1; }
[ ${#exp} -lt 12 ] || { echo "The end of the new cards is $exp. In a card the time is in seconds, and that looks like milliseconds."; exit 1; }
[ "$exp" -gt $((now + 30)) ] || { echo "The new cards end before Ruth can use them."; exit 1; }
[ "$exp" -le $((now + 43200)) ] || { echo "The new cards are good for more than twelve hours. A lost telephone would be a door for all that time."; exit 1; }
[ "$(ask "$(sign "{\"name\":\"ruth\",\"role\":\"boss\",\"card\":1234,\"exp\":$((now - 60))}")")" != 200 ] || { echo "A card that ended one minute ago still opens the door."; exit 1; }
r=$(ask "$(sign '{"name":"ruth","role":"boss","card":1234}')"); [ "$r" != 200 ] || { echo "The old cards, which do not say when they end, still open the door. The one of Paul is one of them."; exit 1; }
[ "$r" != 500 ] || { echo "Somebody comes with an old card, which does not say when it ends, and the page fails. get gives null when there is nothing."; exit 1; }
echo "Every card has an end."
