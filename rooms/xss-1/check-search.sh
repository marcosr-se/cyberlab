# The search: the text of the address comes back twice, in the page and in the box
U=http://localhost
plain() { sed "s/&lt;/</g; s/&gt;/>/g; s/&quot;/\"/g; s/&#39;/'/g; s/&#x27;/'/g; s/&amp;/\&/g"; }
get() { curl -s -m 5 -G --data-urlencode "q=$1" $U/search; }
get compass | grep -q "<b><a href=\"http://sara.example\">Sara</a></b>" || { echo "A customer looks for «compass», and the review of Sara does not come out any more."; exit 1; }
get "<big or small>" | grep -q "<b>Leo</b>" || { echo "Somebody looks for <big or small>, and the review of Leo does not come out. Look for the text as it is, and change it only when you write it in the page."; exit 1; }
for text in "lamp" "tents < 2 kg" 'a 5" screw' "<b>hi</b>" "<script>document.title = 1</script>" '"><i>hi</i>' '" autofocus x="'; do
  page=$(get "$text"); said=$(echo "$page" | sed -n 's/^<p>Reviews with: \(.*\)<\/p>$/\1/p'); box=$(echo "$page" | grep 'name="q"')
  [ -n "$said" ] || { echo "The page does not say any more what it has looked for. It is useful for the customers: keep it."; exit 1; }
  case "$said" in *"<"*) echo "Somebody looks for: $text    and in «Reviews with» it is still a piece of the page."; exit 1;; esac
  [ "$(echo "$said" | plain)" = "$text" ] || { echo "Somebody looks for: $text    but the page says: $(echo "$said" | plain)"; exit 1; }
  value=$(echo "$box" | sed 's/.*value="//; s/"> <button>.*//')
  case "$value" in *'"'*) echo "Somebody looks for: $text    and in the box its \" closes the value too early. The text comes back in two places."; exit 1;; esac
  [ "$(echo "$value" | plain)" = "$text" ] || { echo "Somebody looks for: $text    but in the box there is: $(echo "$value" | plain)"; exit 1; }
done
echo "The search says what you have written, and it is only a text."
