# The two pages of the workshop: the same honest answers as before, and no text that becomes a command
U=http://localhost
plain() { sed "s/&lt;/</g; s/&gt;/>/g; s/&quot;/\"/g; s/&#39;/'/g; s/&amp;/\&/g"; }
label() { curl -s -m 5 -G --data-urlencode "name=$1" $U/label | plain | grep '^| ' | sed 's/^| //; s/ |$//'; }
stock() { curl -s -m 5 -G --data-urlencode "what=$1" $U/stock | plain | grep '; [0-9]' | sed 's/.*<pre>//; s/<\/pre>.*//'; }
curl -s -m 5 $U/ | grep -q "The workshop of Porto" || { echo "The website does not answer."; exit 1; }
for name in "Ada" "Fox & Sons" "Ada; echo x" 'Ada $(id)' "-50 % today"; do
  got=$(label "$name"); [ "$got" = "$name" ] || { echo "Somebody asks for a label with this name: $name    and the label says: ${got:-nothing}"; exit 1; }
done
is() { got=$(stock "$1"); [ "$got" = "$2" ] || { echo "Somebody looks for «$1», and the page shows: ${got:-nothing}    It should show: ${2:-nothing}"; exit 1; }; }
is gauge "Rain gauge; 9"; is LAMP "$(grep -i lamp /srv/site/stock.csv)"; is "reading lamp" "Reading lamp; 12"
for what in "compass; cat /srv/site/stock.csv" "gauge App.java" '$(echo gauge)' "gauge & echo x; 1" "-v potato" "gauge -v" "'"; do is "$what" ""; done
echo "The two pages do their work, and nobody can write a command in them."
