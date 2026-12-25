# The reviews: what goes in has to come out exactly the same, in its product and in no other
U=http://localhost
reviews() { curl -s -m 5 "$U/product?id=$1" | grep '^ *<li>'; }
send() { curl -s -m 5 -o /dev/null -w '%{http_code}' --data-urlencode "product=$1" --data-urlencode "text=$2" $U/review; }
html() { printf '%s' "$1" | sed "s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/\"/\&quot;/g; s/'/\&#39;/g"; }
others() { for i in 1 2 3 4 5 6 8 9; do reviews $i; done; }
[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$U/product?id=7")" = 200 ] || { echo "The page of a product does not work any more."; exit 1; }
first=$(others)
for text in "It lasts the whole night" "It's perfect, and it doesn't weigh much" "good'), (2, 'bad" "' || (SELECT name FROM products WHERE public = FALSE) || '" "a -- b"; do
  before=$(reviews 7 | grep -c .)
  code=$(send 7 "$text")
  [ "$code" = 302 ] || { echo "Somebody sends this review: $text    The shop answers $code, and it should accept it."; exit 1; }
  [ "$(reviews 7 | grep -c .)" = $((before + 1)) ] || { echo "Somebody sends one review: $text    The page of the product should have one more, and it does not."; exit 1; }
  reviews 7 | tail -1 | grep -qF "<li>$(html "$text")</li>" || { echo "Somebody sends this review: $text    It comes out as another text. It has to come out exactly as it went in."; exit 1; }
done
[ "$(others)" = "$first" ] || { echo "Somebody writes a review of the battery pack, and it appears in another product. The text is still read as SQL."; exit 1; }
grep -qE "'\" *\+ *text" /srv/site/App.java && { echo "It works today, because you change the apostrophes. But the text is still inside the SQL. Send it apart, with a ?."; exit 1; }
echo "What the customers write comes out exactly as it went in."
