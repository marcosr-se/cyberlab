# The signature: always looked at, and it does not matter what the card says about itself
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; end=$(($(date +%s) + 600))
pack() { printf '%s' "$1" | base64 | tr -d '=\n' | tr '+/' '-_'; }
ask() { curl -s -m 5 -o "$D/page" -w '%{http_code}' -b "card=$1" $U/takings; }
says=$(pack "{\"name\":\"ruth\",\"role\":\"boss\",\"card\":1234,\"exp\":$end}")
card=$(curl -s -m 5 -i -d user=ruth -d password=ruth-7Kp $U/login | tr -d '\r' | sed -n 's/^[Ss]et-[Cc]ookie: card=\([^;]*\).*/\1/p')
[ -n "$card" ] && [ "$(ask "$card")" = 200 ] && grep -q euros "$D/page" || { echo "Ruth is the boss. She logs in, and she does not see the takings of today."; exit 1; }
for way in none None HS512 RS256 hs256 lamp; do
  [ "$(ask "$(pack "{\"alg\":\"$way\"}").$says.")" != 200 ] || { echo "Somebody writes their own card. It says that it is of the boss, its way of signing is «${way}», and it has no signature. The shop opens the door."; exit 1; }
done
[ "$(ask "$(pack '{}').$says.")" != 200 ] || { echo "Somebody writes their own card, and it does not say how it is signed. The shop opens the door."; exit 1; }
[ "$(ask "$(pack '{"alg":"HS256"}').$says.${card##*.}")" != 200 ] || { echo "Somebody puts on their own card the signature of another one, and the shop opens the door."; exit 1; }
for odd in x .. "${card%.*}." "${card%.*}" "%%%.%%%.%%%" "$(pack '{"alg":"HS256"}')..." ; do r=$(ask "$odd"); [ "$r" != 200 ] && [ "$r" != 500 ] || { echo "Somebody brings a broken card, and the shop answers $r."; exit 1; }; done
echo "Only the cards that the shop has signed open the door."
