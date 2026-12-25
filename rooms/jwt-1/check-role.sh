# The role: what the shop knows today, and not what the card said that day
U=http://localhost; end=$(($(date +%s) + 600))
sign() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Card /srv/site/secret.txt '{"alg":"HS256"}' "{\"card\":1234,\"name\":\"$1\",\"role\":\"$2\",\"exp\":$end}"; }
ask() { local card; card=$(sign "$1" "$2"); curl -s -m 5 -o /dev/null -w '%{http_code}' -b "card=$card" $U/takings; }
[ "$(ask ruth boss)" = 200 ] || { echo "Ruth is the boss, with a good card, and she does not see the takings."; exit 1; }
r=$(ask paul boss); [ "$r" != 200 ] || { echo "Paul does not work here any more. With a card of this morning, he still sees the takings."; exit 1; }
[ "$r" != 500 ] || { echo "Paul comes with his card, and the page fails. person() gives null for somebody who is not in the list."; exit 1; }
[ "$(ask iker boss)" != 200 ] || { echo "Iker was the boss for one day, when Ruth was ill. Today he is a seller, and with the card of that day he still sees the takings."; exit 1; }
echo "The card says who you are, and the shop says what you may do."
