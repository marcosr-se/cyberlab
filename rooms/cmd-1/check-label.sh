# The labels: each one has to say exactly what the customer has written
U=http://localhost
plain() { sed "s/&lt;/</g; s/&gt;/>/g; s/&quot;/\"/g; s/&#39;/'/g; s/&amp;/\&/g"; }
label() { curl -s -m 5 -G --data-urlencode "name=$1" $U/label | plain | grep '^| ' | sed 's/^| //; s/ |$//'; }
while IFS= read -r name; do
  got=$(label "$name")
  [ "$got" = "$name" ] || { echo "Somebody asks for a label with this name: $name    and the label says: ${got:-nothing}"; exit 1; }
done <<'N'
Ada
Fox & Sons
Salt; Pepper
O'Brien
The "Blue" Lamp
Day && Night
Lamps | Tents
$HOME
$(id)
`id`
Two  spaces
* Stars *
N
echo "Every label says what the customer wrote, with all its signs."
