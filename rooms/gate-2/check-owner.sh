# With an account: what one owner can do to another
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; left=0
ask() { j=$1; shift; curl -s -m 5 -b "$D/$j" -c "$D/$j" "$@"; }
into() { ask "$1" -o /dev/null -d "user=$1" -d "password=$2" $U/login; }
into mia mia123; into leo leo-9Tq; into office office-2Bv
ids() { ask "$1" $U/bookings | grep -o 'booking?id=[0-9]*' | cut -d= -f2; }
mine=$(ids mia); his=$(ids leo | head -1); [ -n "$mine" ] && [ -n "$his" ] || { echo "Mia or Leo cannot log in, or do not see their bookings."; exit 1; }
for i in $mine; do ask mia "$U/booking?id=$i" | grep -q "Blue Gull" || { echo "Mia opens her own booking $i, and she cannot see it."; exit 1; }; done
ask office "$U/booking?id=$his" | grep -q "Little Wave" || { echo "The office opens the booking of an owner, and cannot see it. It is their work."; exit 1; }
off() { ask office "$U/booking?id=$1" | grep -q "<b>Cancelled</b>"; }
id=; for i in $mine; do off $i || { id=$i; break; }; done; [ -n "$id" ] || { echo "All the bookings of Mia are cancelled already. Type restart-site, and check again."; exit 1; }
ask leo "$U/booking?id=$id" | grep -q "Blue Gull" && left=$((left + 1))
# Another website: the browser brings the cookie of Mia, and nothing else
lax=$(curl -s -m 5 -i -d user=mia -d password=mia123 $U/login | grep -i '^set-cookie' | grep -ic 'samesite=\(lax\|strict\)')
bad=0; ask mia -o /dev/null "$U/cancel?id=$id"; off $id && bad=1
[ $bad = 0 ] && { ask mia -o /dev/null -d "id=$id" $U/cancel; off $id && [ "$lax" = 0 ] && bad=1; }
if [ $bad = 0 ] && ! off $id; then
  page=$(ask mia "$U/booking?id=$id"); form=$(echo "$page" | tr '\n' ' ' | grep -o '<form[^>]*>.*</form>')
  echo "$form" | grep -qi 'method="\?post' && echo "$form" | grep -q '/cancel' || { echo "Mia opens her booking to cancel it, and there is no form that sends a POST to /cancel."; exit 1; }
  fields=(); while IFS= read -r f; do n=$(echo "$f" | sed -n 's/.*name="\([^"]*\)".*/\1/p'); v=$(echo "$f" | sed -n 's/.*value="\([^"]*\)".*/\1/p'); [ -z "$n" ] || fields+=(--data-urlencode "$n=$v"); done < <(echo "$form" | grep -o '<input[^>]*>')
  to=$(echo "$form" | sed 's/.*action="\([^"]*\)".*/\1/; s/&amp;/\&/g')
  ask leo -o /dev/null "${fields[@]}" "$U$to"; off $id && { echo "Leo sends the form that cancels the booking of Mia, and it is cancelled."; exit 1; }
  ask mia -o /dev/null "${fields[@]}" "$U$to"; off $id || { echo "Mia presses the button that cancels her booking, and it is not cancelled."; exit 1; }
fi
left=$((left + bad))
[ $left = 0 ] || { echo "With an account, it is still possible to see or to change something of another owner, or to make them change it without knowing. Ways left: $left, of the two that there were."; exit 1; }
echo "Each owner sees and changes only what is theirs, and only when they want to."
