# The search box: first as a customer, and then with texts that are also SQL
U=http://localhost
find() { curl -s -m 5 -w '\n%{http_code}' -G --data-urlencode "q=$1" $U/search; }
names() { grep -o 'id=[0-9]*">[^<]*' | sed 's/.*>//' ; }
all=$(curl -s -m 5 "$U/products?sort=name" | names | sort)
want() { got=$(find "$1" | names | sort); [ "$got" = "$2" ] || { echo "A customer looks for «$1», and the page does not show what it should. $3"; exit 1; }; }
want lamp "$(echo "$all" | grep -i lamp)" "The search has to work as before."
want "rain gauge" "$(echo "$all" | grep -i 'rain gauge')" "The search has to work as before."
want zzz "" "The search has to work as before."
want "keeper's" "$(echo "$all" | grep -i keeper)" "It is an honest text: the shop sells a lighthouse keeper's lamp."
want "sailor's compass" "$(echo "$all" | grep -i sailor)" "It is an honest text: the shop sells a sailor's compass."
for q in "%' OR 1=1 --" "lamp' OR public = FALSE --" "' OR 'a'='a" "lamp'' OR 1=1 --" "%' OR public = FALSE OR name LIKE '" "lamp%' --"; do
  page=$(find "$q")
  [ "$(echo "$page" | tail -1)" != 500 ] || { echo "The page fails with this text: $q    It is a strange name for a product, and nothing more. The answer is that there is nothing with that name."; exit 1; }
  [ -z "$(echo "$page" | names)" ] || { echo "Somebody writes $q    and the page answers with products. The text of the visitor is still read as SQL."; exit 1; }
done
grep -qE "LIKE '%\" *\+" /srv/site/App.java && { echo "It works today, because you change the apostrophes. But the text is still inside the SQL, and each database has more ways of ending a text: in MySQL, also the \\ counts. Send it apart, with a ?."; exit 1; }
echo "Everybody finds the keeper's lamp, and a strange text is only a strange text."
