# The people who have an account: how long they are inside, and what they are told
U=http://localhost; T=/srv/site/repairs.csv; D=$(mktemp -d); cp $T "$D/repairs"; trap 'cat "$D/repairs" > $T; rm -rf "$D"' EXIT; left=0; now=$(date +%s)
card=$(curl -s -m 5 -i -d user=leo -d password=leo-9Tq $U/login | tr -d '\r' | sed -n 's/^[Ss]et-[Cc]ookie: card=\([^;]*\).*/\1/p')
code() { curl -s -m 5 -o /dev/null -w '%{http_code}' -b "card=$1" $U/account; }
[ "$(code "$card")" = 200 ] || { echo "Leo logs in, and he does not see his account."; exit 1; }
row=$(grep '^2042,' $T); f() { echo "$row" | cut -d, -f"$1"; }; ask() { curl -s -m 5 -b "card=$card" "$U/api/repairs/$1"; }
r=$(ask 2042); for k in 3 4 5; do echo "$r" | grep -q "$(f $k)" || { echo "The app of Leo shows what it is, how it is going and the price of his repair, the 2042. In the answer there is no «$(f $k)»."; exit 1; }; done
other=$(grep ',mia,' $T | head -1 | cut -d, -f1); [ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -b "card=$card" "$U/api/repairs/$other")" = 404 ] || { echo "Leo asks for a repair of Mia, and the answer is not 404."; exit 1; }
[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -X PATCH -b "card=$card" -d '{"city":"Vigo"}' $U/api/me)" = 200 ] || { echo "Leo cannot change his city any more."; exit 1; }
sign() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Card /srv/site/secret.txt '{"alg":"HS256"}' "$1"; }
good=$(sign "{\"name\":\"leo\",\"exp\":$((now + 900))}"); [ "$(code "$good")" = 200 ] || { echo "Leo has a good card, for fifteen more minutes, and the workshop does not let him in."; exit 1; }
past=$(sign "{\"name\":\"leo\",\"exp\":$((now - 60))}"); never=$(sign '{"name":"leo"}')
bad=0; for c in "$past" "$never"; do s=$(code "$c"); [ "$s" = 200 ] && bad=1; [ "$s" = 500 ] && { echo "Somebody comes with a card that does not say when it ends, and the page fails."; exit 1; }; done; left=$((left + bad))
{ sed -n 1p "$D/repairs" | sed 's/$/,margin/'; sed 1d "$D/repairs" | sed 's/$/,margin-of-ours/'; } > $T; r=$(ask 2042); cat "$D/repairs" > $T
echo "$r" | grep -q "$(f 6)\|$(f 7)\|margin-of-ours" && left=$((left + 1))
[ $left = 0 ] || { echo "There is still something wrong with the people who have an account. Ways left: $left, of the two that there were. For the app, imagine that tomorrow the table has one column more."; exit 1; }
echo "They are inside for one hour, and they are told what they need."
