# Without an account. First what everybody needs, and then what nobody should get.
U=http://localhost; left=0
get() { curl -s -m 5 -G "$@"; }
get --data-urlencode "name=gull" $U/boats | grep -q "Blue Gull" && get --data-urlencode "name=Queen's" $U/boats | grep -q "Gull, place" || { echo "A visitor looks for a boat that is in the harbour, and does not find it. One of them is called Queen's Gull."; exit 1; }
get --data-urlencode "file=rules.txt" $U/paper | grep -q "three knots" && get --data-urlencode "file=prices.txt" $U/paper | grep -q "18 euros" || { echo "A visitor cannot read the rules or the prices of the harbour any more."; exit 1; }
curl -s -m 5 $U/board | grep -q "The crane is closed" || { echo "A visitor cannot read the board any more."; exit 1; }
bad=0; for q in "%' OR 1=1 --" "x' OR private = TRUE --" "' OR 'a'='a" "%' OR private = TRUE OR name LIKE '" "x' UNION SELECT boat, owner FROM bookings --" "x' UNION SELECT owner, boat FROM bookings --"; do
  get --data-urlencode "name=$q" $U/boats | grep -q ", place" && bad=1; done
grep -qE "LIKE '%\" *\+" /srv/site/App.java && bad=1      # with other quotes, but still inside the SQL
left=$((left + bad))
bad=0; for f in ../harbour.sql ../harbour.conf ../App.java papers/../../harbour.conf ./../harbour.conf /srv/site/harbour.conf /etc/passwd ../../../etc/passwd rules.txt/../../harbour.conf; do
  get --data-urlencode "file=$f" $U/paper | grep -q "INSERT INTO\|mail.server\|public class\|root:" && bad=1; done; left=$((left + bad))
curl -s -m 5 -L $U/all-bookings | grep -q "Booking [0-9]" && left=$((left + 1))
[ $left = 0 ] || { echo "A stranger, without any account, still gets something that is not for them. Ways left: $left, of the three that there were."; exit 1; }
echo "A stranger only gets what is for everybody."
