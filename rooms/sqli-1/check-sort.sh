# The list: the two orders that the shop offers, and nothing else
U=http://localhost
get() { curl -s -m 5 -w '\n%{http_code}' -G --data-urlencode "sort=$1" $U/products; }
ids() { grep -o 'id=[0-9]*' | cut -d= -f2 | tr '\n' ' '; }
byname="5 7 1 3 2 6 8 9 4 "; byprice="7 3 2 6 4 1 5 8 9 "
[ "$(get name | ids)" = "$byname" ] || { echo "The link «by name» does not show the nine products by their name."; exit 1; }
[ "$(get price | ids)" = "$byprice" ] || { echo "The link «by price» does not show the nine products from the cheapest to the dearest."; exit 1; }
[ "$(curl -s -m 5 $U/products | ids)" = "$byname" ] || { echo "Without «sort» in the address, the list was by name. Now it is not."; exit 1; }
for s in "price DESC" "-price" "name DESC" "stock" "id" "(SELECT 1)" "price; SELECT 1" "'"; do
  page=$(get "$s"); code=$(echo "$page" | tail -1); order=$(echo "$page" | ids)
  [ "$code" != 500 ] || { echo "The page fails with sort=$s    The shop only offers two orders: decide what it does with any other word."; exit 1; }
  [ -z "$order" ] || [ "$order" = "$byname" ] || [ "$order" = "$byprice" ] || { echo "With sort=$s the list comes in an order that the shop does not offer. The word of the visitor is still inside the SQL."; exit 1; }
done
echo "Two orders, and no other word gets into the SQL."
