# The words: the shop does not say who is a customer
U=http://localhost
say() { p=$1; shift; curl -s -m 5 -w '\n%{http_code}' "$@" $U$p; }
[ "$(say /login -d user=leo -d password=leo-9Tq | tail -1)" = 302 ] || { echo "Leo cannot log in any more."; exit 1; }
a=$(say /login -d user=leo -d password=nothing); b=$(say /login -d user=nobody77 -d password=nothing)
[ "$(echo "$a" | tail -1)" = 401 ] || { echo "Leo writes a wrong password, and the answer is not 401 any more."; exit 1; }
[ "$a" = "$b" ] || { echo "At the door: the answer for Leo with a wrong password, and the answer for somebody who is not a customer, are still different."; exit 1; }
a=$(say /forgot -d user=leo); b=$(say /forgot -d user=nobody77)
tail -1 /var/log/site/emails.log | grep -q "^To: leo " || { echo "Leo asks for a new password, and no email goes out for him. Or one goes out for somebody who does not exist."; exit 1; }
[ "$a" = "$b" ] || { echo "In «I have forgotten my password»: the answer for Leo, and the answer for somebody who is not a customer, are still different."; exit 1; }
echo "The shop answers the same to everybody."
