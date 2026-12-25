# The data of a customer: two other websites may read it, and nobody else
U=http://localhost/me; phone=$(grep '^mia,' /srv/site/customers.csv | cut -d, -f5)
ask() { curl -s -i -m 5 "$@" $U | tr -d '\r'; }
get() { sed '/^$/q' | grep -i "^$1:" | cut -d: -f2- | sed 's/^ *//'; }                # the value of a header
r=$(ask); echo "$r" | grep -q "$phone" || { echo "Our own page asks for the data. Its request does not bring any Origin, and now it does not receive the data. Can origin be null in your program?"; exit 1; }
for o in https://m.lantern.example https://magazine.example; do
  for verb in GET OPTIONS; do
    r=$(ask -X $verb -H "Origin: $o")
    [ "$(echo "$r" | get access-control-allow-origin)" = "$o" ] || { echo "$o is one of the two that may read the data. It sends a $verb, and the answer does not give it permission."; exit 1; }
    [ "$(echo "$r" | get access-control-allow-credentials)" = true ] || { echo "$o has permission, but without Access-Control-Allow-Credentials: true its visitors come without their cookie."; exit 1; }
  done
  ask -H "Origin: $o" | grep -q "$phone" || { echo "$o has permission, and the data does not arrive."; exit 1; }
done
ask -X OPTIONS -H "Origin: https://m.lantern.example" | get access-control-allow-methods | grep -q PATCH || { echo "The page for telephones cannot change the city any more: the answer to OPTIONS does not speak of PATCH."; exit 1; }
for o in https://free-lamps.example null http://magazine.example https://magazine.example:8443 https://magazine.example.gifts.example https://my-magazine.example https://prizes-lantern.example \
         https://m.lantern.example.gifts.example https://old.lantern.example http://m.lantern.example https://xm.lantern.example "https://magazine.example, https://m.lantern.example"; do
  for verb in GET OPTIONS; do
    case $(ask -X $verb -H "Origin: $o" | get access-control-allow-origin) in
      "$o") echo "$o sends a $verb, and the shop gives it permission to read the answer."; exit 1;;
      "*") echo "The answer says that everybody may read it: Access-Control-Allow-Origin: *"; exit 1;;
      null) echo "The answer gives permission to null, and any website can be null."; exit 1;; esac
  done
done
ask | get vary | grep -qi origin || { echo "The list is good. But the answer changes with the Origin, and it does not say so. Put the header Vary in all the answers, also when nobody gets permission."; exit 1; }
for verb in GET OPTIONS; do ask -X $verb -H "Origin: https://magazine.example" | get vary | grep -qi origin || { echo "Without an Origin the answer says Vary: Origin. When the magazine asks with $verb, it does not."; exit 1; }; done
echo "Two websites may read the answer, and the browser will keep it from all the others."
