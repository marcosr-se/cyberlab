# The order: only what the app needs, also when tomorrow the table has one column more
U=http://localhost; T=/srv/site/orders.csv; D=$(mktemp -d); cp $T "$D/orders"; trap 'cat "$D/orders" > $T; rm -rf "$D"' EXIT
key=$(grep ',lola$' /srv/site/keys.csv | cut -d, -f1); other=$(grep ',ada$' /srv/site/keys.csv | cut -d, -f1)
ask() { curl -s -m 5 -w '\n%{http_code}' -H "Authorization: Bearer $1" "$U/api/v2/orders/$2"; }
line=$(grep '^1042,' $T); field() { echo "$line" | cut -d, -f"$1"; }
r=$(ask "$key" 1042); [ "$(echo "$r" | tail -1)" = 200 ] || { echo "Lola asks for her order, the 1042, and the shop answers $(echo "$r" | tail -1)."; exit 1; }
for f in 1 3 4 6 7; do echo "$r" | grep -q "\"$(field $f)\"\|:$(field $f)[,}]" || { echo "The app shows five things: number, what, price, status and courier. In the answer there is no «$(field $f)», or it is mixed with something else."; exit 1; }; done
echo "$r" | grep -q '"cost"\|"phone"' && { echo "The answer still says what the lamp costs the shop, or the telephone of the driver."; exit 1; }
echo "$r" | grep -q "$(field 8)" && { echo "The telephone of the driver is still in the answer, with another name."; exit 1; }
{ sed -n 1p "$D/orders" | sed 's/$/,note/'; sed 1d "$D/orders" | sed 's/$/,argues a lot/'; } > $T
ask "$key" 1042 | grep -q 'argues a lot' && { echo "Tomorrow somebody adds a column to the table, with notes about the customers, and the app sends it too. Do not take out what is bad: put in what is good."; exit 1; }
cat "$D/orders" > $T
[ "$(ask "$other" 1042 | tail -1)" != 200 ] || { echo "Ada asks for the order of Lola, and she can see it."; exit 1; }
echo "The app receives what it shows, and nothing more."
