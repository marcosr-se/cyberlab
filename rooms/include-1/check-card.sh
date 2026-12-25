# The card: the message comes out as it was written, also with its braces, and nothing in it is worked out
U=http://localhost
plain() { sed "s/&lt;/</g; s/&gt;/>/g; s/&quot;/\"/g; s/&#39;/'/g; s/&amp;/\&/g"; }
card() { curl -s -m 5 -G --data-urlencode "to=$1" --data-urlencode "message=$2" $U/card; }
card Noa "Happy birthday" | grep -q "For Noa, with a Reading lamp" || { echo "The first line of the card has to go on saying: For Noa, with a Reading lamp."; exit 1; }
while IFS= read -r m; do
  got=$(card Noa "$m" | plain | grep -v 'For Noa\|^Lantern Supplies' | grep -cxF -- "$m")
  [ "$got" = 1 ] || { echo "Somebody writes: $m    and the card says another thing. It has to come out letter by letter."; exit 1; }
done <<'N'
Happy birthday
You are my {{favourite person}}
{{7 * 7}}
{{cost}}
{{what}} {{to}}
{{ {{cost}} }}
It costs $10, or \2
2 < 3 & "yes"
N
[ "$(card '{{cost}}' hello | plain | grep -c 'For {{cost}}, with')" = 1 ] || { echo "Somebody writes {{cost}} in the box of the name, and the card does not say it as it is."; exit 1; }
card Noa '<b>hello</b>' | grep -q '<b>' && { echo "Now the message goes to the page without Web.escape. You had that one well done."; exit 1; }
echo "The template is yours, and the message is only a message."
