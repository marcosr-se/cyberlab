# When somebody leaves, nothing of them stays behind
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
for j in library phone; do curl -s -m 5 -o /dev/null -c "$D/$j" -d user=sara -d password=sara-4Kd $U/login; done
see() { curl -s -m 5 -b "$D/$1" $U/bookings | grep -q "Hello, sara"; }
see library && see phone || { echo "Sara cannot log in any more."; exit 1; }
form=$(curl -s -m 5 -b "$D/library" $U/bookings | tr '\n' ' ' | grep -o '<form[^>]*logout[^>]*>.*</form>')
if [ -n "$form" ]; then
  fields=(-d "x=1"); while IFS= read -r f; do n=$(echo "$f" | sed -n 's/.*name="\([^"]*\)".*/\1/p'); v=$(echo "$f" | sed -n 's/.*value="\([^"]*\)".*/\1/p'); [ -z "$n" ] || fields+=(--data-urlencode "$n=$v"); done < <(echo "$form" | grep -o '<input[^>]*>')
  curl -s -m 5 -o /dev/null -b "$D/library" "${fields[@]}" $U/logout
else curl -s -m 5 -o /dev/null -b "$D/library" $U/logout; fi
see library && { echo "Sara has left, and somebody who had seen her cookie goes on in her account."; exit 1; }
see phone || { echo "Sara leaves in the library, and she is thrown out of her telephone too. She did not ask for that."; exit 1; }
echo "Who leaves, leaves."
