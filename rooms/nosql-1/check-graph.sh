# The person: whoever asks sees all of theirs, and only the name of the others, whatever the way
U=http://localhost/graphql; D=/srv/site; key() { grep ",$1\$" $D/keys.csv | cut -d, -f1; }
ask() { curl -s -m 5 -w '\n%{http_code}' -H "Authorization: Bearer $1" -d "{\"query\":\"$(printf '%s' "$2" | sed 's/"/\\"/g')\"}" $U; }
of() { grep "\"id\":\"$1\"" $D/customers.json | grep -o "$2\":\"[^\"]*" | cut -d'"' -f3; }
lola=$(key lola); r=$(ask "$lola" '{ me { name city phone orders { number what price courier } } }')
echo "$r" | grep -q "$(of lola phone)" && echo "$r" | grep -q "$(of lola city)" && echo "$r" | grep -q 1042 || { echo "Lola asks for her own telephone, her city and her orders, and she does not receive them all."; exit 1; }
ask "$lola" '{ order(number: 1042) { what courier customer { name phone } } }' | grep -q "$(of lola phone)" || { echo "In the order of Lola, the customer is Lola. She has to see her own telephone there too."; exit 1; }
ask "$lola" '{ product(name: "barometer") { price reviews { stars text by { name } } } }' | grep -q 'storm' || { echo "The reviews of the barometer do not come out any more, with the name of who wrote them."; exit 1; }
for p in "ship lamp" barometer "brass compass"; do
  by=$(grep "\"product\":\"$p\"" $D/reviews.json | grep -o 'by":"[^"]*' | cut -d'"' -f3 | head -1)
  ask "$lola" "{ product(name: \"$p\") { reviews { by { name } } } }" | grep -q "$(of "$by" name)" || { echo "The name of who wrote a review is public, and now it does not come out."; exit 1; }
  ask "$lola" "{ product(name: \"$p\") { reviews { by { phone } } } }" | grep -q "$(of "$by" phone)" && { echo "Lola asks for the reviews of the $p, and from there she reaches the telephone of who wrote them."; exit 1; }
  ask "$lola" "{ product(name: \"$p\") { reviews { by { city } } } }" | grep -q '"city": "' && { echo "The telephone is closed. But Lola still sees the city where the author of a review lives."; exit 1; }
  ask "$lola" "{ product(name: \"$p\") { reviews { by { orders { number what customer { phone } } } } } }" | grep -q '"number": [0-9]' && { echo "Lola goes from a review to its author, and from there to everything that they have bought."; exit 1; }
done
by=$(grep barometer $D/reviews.json | grep -o 'by":"[^"]*' | cut -d'"' -f3); mine=$(key "$by")
ask "$mine" '{ product(name: "barometer") { reviews { by { phone } } } }' | grep -q "$(of "$by" phone)" || { echo "The author of the review asks for it, and does not see their own telephone. Compare who asks with who it is: do not close it for everybody."; exit 1; }
ask "$mine" '{ order(number: 1042) { what } }' | grep -q 'ship lamp' && { echo "Another customer asks for the order 1042, which is the one of Lola, and sees it."; exit 1; }
[ "$(ask nobody '{ me { name } }' | tail -1)" = 401 ] || { echo "Somebody without a key asks, and the answer is not 401."; exit 1; }
secret=$(sed -n 2p $D/orders.json | grep -oE '"[A-Za-z]+":[0-9]+}' | cut -d'"' -f2)
ask "$lola" "{ me { orders { $secret } } }" | grep -q "\"$secret\": [0-9]" && { echo "The people are closed. But anybody can still ask for $secret in an order. Take it out of the schema."; exit 1; }
echo "Each one sees what is theirs, and it does not matter which way they come."
