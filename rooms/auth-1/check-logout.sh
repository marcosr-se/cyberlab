# Log out: the number of the session is worth nothing any more
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
into() { curl -s -m 5 -o /dev/null -w '%{http_code}' -c "$D/$1" -d "user=leo" -d "password=leo-9Tq" $U/login; }
see() { curl -s -m 5 -b "$D/$1" $U/account; }
for j in home library; do [ "$(into $j)" = 302 ] && see $j | grep -q "Hello, leo" || { echo "Leo cannot log in any more, or does not see his account."; exit 1; }; done
curl -s -m 5 -o /dev/null -b "$D/library" -d "" -X POST $U/logout
if see library | grep -q "Hello, leo"; then
  grep -qE 'Max-Age=0|Expires=' /srv/site/App.java && { echo "The browser of the library forgets the cookie, but the shop still knows that number: whoever has kept it goes in."; exit 1; }
  echo "Leo logs out in the library. The next person opens /account, and sees the account of Leo."; exit 1
fi
see home | grep -q "Hello, leo" || { echo "Leo logs out in the library, and he is also out at home. Close only the session that asks for it."; exit 1; }
[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -d "" -X POST $U/logout)" != 500 ] || { echo "Somebody without any session presses Log out, and the page fails."; exit 1; }
echo "Out is out."
