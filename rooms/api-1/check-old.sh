# The old door: it still works for the old telephones, with the same rules as the new one
U=http://localhost/api/v1/orders; key=$(grep ',lola$' /srv/site/keys.csv | cut -d, -f1); other=$(grep ',ada$' /srv/site/keys.csv | cut -d, -f1)
ask() { curl -s -m 5 -w '\n%{http_code}' -H "Authorization: Bearer $1" "$U/$2"; }
[ "$(ask "$other" 1042 | tail -1)" != 200 ] || { echo "Ada asks the old version for the order of Lola, and she sees it whole."; exit 1; }
r=$(ask "$key" 1042); [ "$(echo "$r" | tail -1)" = 200 ] && echo "$r" | grep -q 'ship lamp' || { echo "Lola has the app of 2024, and she cannot see her own order any more. Last night there were customers like her."; exit 1; }
[ "$(ask nobody 1042 | tail -1)" = 401 ] || { echo "Somebody without a key asks the old version, and the answer is not 401."; exit 1; }
echo "$r" | grep -q '"cost"\|"phone"' && { echo "The old version still says the cost and the telephone of the driver."; exit 1; }
echo "Two doors, and one rule."
