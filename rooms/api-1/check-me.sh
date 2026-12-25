# The changes: the name and the city, and it does not matter what else comes
U=http://localhost/api/v2/me; T=/srv/site/customers.csv; D=$(mktemp -d); cp $T "$D/customers"; trap 'cat "$D/customers" > $T; rm -rf "$D"' EXIT
key=$(grep ',lola$' /srv/site/keys.csv | cut -d, -f1); row() { grep '^lola,' $T; }
send() { curl -s -m 5 -o /dev/null -w '%{http_code}' -X PATCH -H "Authorization: Bearer $key" -d "$1" $U; }
[ "$(send '{"city":"Lugo"}')" = 200 ] && row | grep -q ',Lugo,' || { echo "Lola moves to Lugo, she writes it in the app, and the shop does not keep it."; exit 1; }
[ "$(send '{"name":"Lola Rey"}')" = 200 ] && row | grep -q ',Lola Rey,Lugo,' || { echo "Lola changes her name in the app, and the shop does not keep it, or it loses the city."; exit 1; }
send '{"city":"Lugo","discount":"90"}' > /dev/null; row | grep -q ',90' && { echo "Together with the city, somebody sends discount: 90. Now everything is almost free for them."; exit 1; }
send '{"customer":"ada"}' > /dev/null; row > /dev/null || { echo "Somebody sends customer: ada. Now they are another person."; exit 1; }
cat "$D/customers" > $T; { sed -n 1p "$D/customers" | sed 's/$/,credit/'; sed 1d "$D/customers" | sed 's/$/,0/'; } > $T
send '{"credit":"5000"}' > /dev/null; row | grep -q '5000' && { echo "Tomorrow the table has a column with the credit of each customer, and anybody writes in it. Do not say what may not be changed: say what may."; exit 1; }
cat "$D/customers" > $T
for odd in '' hello '[]' '{"city":5}' '{"city"'; do [ "$(send "$odd")" != 500 ] || { echo "Somebody sends «${odd}», and the shop fails."; exit 1; }; done
echo "The customer changes what is theirs."
