# The copies: each language has its own, the page of a person has none, and the lamps are still quick
U=http://localhost; phone=$(grep '^leo,' /srv/site/customers.csv | cut -d, -f3); new() { echo "$RANDOM$RANDOM"; }
lamps() { curl -s -i -m 5 -H "Accept-Language: $1" "$U/lamps?try=$2" | tr -d '\r'; }
t=$(new); lamps it "$t" | grep -q "Le nostre" || { echo "An Italian visitor asks for the lamps, and does not receive them in Italian."; exit 1; }
lamps es "$t" | grep -q "Nuestras" || { echo "First comes somebody from Italy, and then Nina, who asks for Spanish. She receives the copy in Italian."; exit 1; }
lamps en "$t" | grep -q "Our lamps" || { echo "Somebody asks for the lamps in English, after two others, and receives another language."; exit 1; }
for l in it es en; do lamps $l "$t" | grep -qi '^x-cache: hit' || { echo "The second person who asks for the lamps in the same language does not receive a copy. The cache has to go on doing its work."; exit 1; }; done
curl -s -m 5 -o /dev/null "$U/photos/ship-lamp.svg?try=$t"; curl -s -i -m 5 "$U/photos/ship-lamp.svg?try=$t" | tr -d '\r' | grep -qi '^x-cache: hit' || { echo "The photo of the lamp is not kept any more. It is the same for everybody: it can be."; exit 1; }
J=$(mktemp -d); trap 'rm -rf "$J"' EXIT
curl -s -m 5 -o /dev/null -c "$J/leo" -d user=leo -d password=leo-9Tq $U/login
r=$(curl -s -i -m 5 -b "$J/leo" $U/account | tr -d '\r'); echo "$r" | grep -q "$phone" || { echo "Leo opens his account, and he does not see his telephone. If his password is not the usual one any more, type restart-site."; exit 1; }
for p in x.png y.css z.js w.svg orders ""; do
  a="$U/account/$p?try=$(new)"; curl -s -m 5 -o /dev/null -b "$J/leo" "$a"
  curl -s -m 5 "$a" | grep -q "$phone" && { echo "Leo opens /account/$p, and one second later somebody without a session asks for the same address, and sees his telephone."; exit 1; }
done
echo "$r" | sed '/^$/q' | grep -i '^cache-control:' | grep -qi 'no-store' || { echo "Our cache does not keep the page of Leo. Now say it to all the others too: his page needs the header Cache-Control: private, no-store"; exit 1; }
t=$(new); curl -s -m 5 -o /dev/null -H "X-Forwarded-Host: far-away.example" "$U/lamps?try=$t"; curl -s -m 5 "$U/lamps?try=$t" | grep -q far-away && { echo "One visitor writes an X-Forwarded-Host, and the next one receives a page with that link inside. Look again at home."; exit 1; }
echo "What is of everybody is kept, and what is of one person is not."
