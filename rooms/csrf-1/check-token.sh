# The address: only from the form of the shop, and from the session of that person
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
into() { curl -s -m 5 -o /dev/null -c "$D/$1" -d "user=$2" -d "password=$3" $U/login; }
see() { curl -s -m 5 -b "$D/$1" $U/account; }
address() { see "$1" | sed -n 's/.*We send them to: <b>\(.*\)<\/b>.*/\1/p'; }
hidden() { see "$1" | grep -o '<input[^>]*>' | grep -i 'type="hidden"' | head -1; }
name() { echo "$1" | sed 's/.*name="\([^"]*\)".*/\1/'; }; value() { echo "$1" | sed 's/.*value="\([^"]*\)".*/\1/'; }
send() { j=$1; shift; curl -s -m 5 -o /dev/null -w '%{http_code}' -b "$D/$j" "$@" $U/address; }
into a leo leo-9Tq; into b leo leo-9Tq; into c sara sara-4Kd
old=$(address a); [ -n "$old" ] || { echo "Leo cannot log in, or does not see his address."; exit 1; }
no() { [ "$(address a)" = "$old" ] || { send a -d "address=$old" "${@:2}" > /dev/null; echo "$1"; exit 1; }; }
code=$(send a -d "address=Dark alley 1"); no "Another website sends the form of the address, with the cookie of Leo and nothing else, and his orders go to another place."
[ "$code" = 403 ] || { echo "The form arrives without the token, and nothing changes. Good. But the answer is $code, and it has to be 403."; exit 1; }
f=$(hidden a); g=$(hidden c); [ -n "$f" ] || { echo "In the page of the account, the form of the address does not have a hidden field with the token."; exit 1; }
n=$(name "$f"); v=$(value "$f")
[ ${#v} -ge 16 ] || { echo "The token of Leo is $v. It is too short."; exit 1; }
[ "$v" != "$(value "$g")" ] || { echo "Leo and Sara have the same token, so Sara knows the one of Leo."; exit 1; }
code=$(send a -d "address=Dark alley 2" --data-urlencode "$n=$(value "$g")"); no "The form arrives with the token of Sara and the cookie of Leo, and the shop accepts it."
code=$(send a -d "address=Dark alley 3" -d "$n="); no "The form arrives with an empty token, and the shop accepts it."
code=$(send a -d "address=Mill road 13" --data-urlencode "$n=$v"); [ "$(address a)" = "Mill road 13" ] || { echo "Leo changes his address in the page of the shop, the shop answers $code, and the address does not change."; exit 1; }
send a -d "address=$old" --data-urlencode "$n=$v" > /dev/null
echo "Only the form of the shop changes the address, and only for its owner."
