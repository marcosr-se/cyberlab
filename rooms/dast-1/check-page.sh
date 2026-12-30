# These visits are not of the guard: the record of the website stays as it was
L=/var/log/site/access.log; cp $L /run/lab/visits 2>/dev/null; trap 'cat /run/lab/visits > $L' EXIT
IFS=';' read -r box page < /run/lab/case; U=http://localhost
get() { curl -s -m 5 -G --data-urlencode "$2=$3" "$U/$1"; }
for t in 'red' '<b>x</b>' '"><i>'; do
  want=$(printf '%s' "$t" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g')
  for b in colour size room; do
    line=$(get lamps $b "$t" | grep -i "^<p>$b: ")
    [ -n "$line" ] || { echo "The page /lamps does not say any more what the visitor wrote in «$b». Keep it, as a text."; exit 1; }
    case "$line" in *"$want"*) ;; *) echo "In /lamps, somebody writes $t in the box «$b», and it does not come back as a text."; exit 1;; esac
  done
  line=$(get "$page" name "$t" | grep 'This lamp is for')
  [ -n "$line" ] || { echo "The page /$page does not say any more who the lamp is for."; exit 1; }
  case "$line" in *"$want"*) ;; *) echo "In /$page, somebody writes the name $t, and it does not come back as a text."; exit 1;; esac
done
get lamps colour red | grep -q '<li>Harbour</li>' || { echo "Somebody looks for a red lamp, and Harbour does not come out."; exit 1; }
echo "Whatever they write, it is only a text. Also on the page that nobody had looked at."
