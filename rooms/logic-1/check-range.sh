T=http://target; cd "$(mktemp -d)" || exit 1
no() { echo "$*"; exit 1; }
login() { curl -s -m 10 -o /dev/null -c "$1" -d "user=$1&password=$2" $T/login; }
money() { curl -s -m 10 -b "$1" $T/account | grep -oE 'Money: <b>-?[0-9]+' | grep -oE '[-0-9]+$'; }
# order USER DATA: leaves the status in $code, and in $paid what the customer has paid
order() { local before=$(money $1); code=$(curl -s -m 10 -b $1 -o page -w '%{http_code}' -d "$2" $T/order); paid=$((before - $(money $1))); }
login omar omar-5Rf; login mia mia123
[ -n "$(money omar)" ] || no "The account page does not show the money of the customer. The shop must keep working."

# Normal use first
while read -r data euros; do
  order omar "$data"
  [ "$code" = 200 ] && [ $paid = $euros ] || no "A customer with money orders $data: it must cost $euros euros, and the shop answers $code and takes $paid. The shop must keep working."
done <<'X'
lamp=1&cable=2 55
lamp=0&cable=20&station=0 200
station=1 1900
cable=1 10
X
order mia "station=1"; [ $paid = 0 ] && [ "$code" -ge 400 ] || no "Mia can buy a station without having the money."

# Then what nobody imagined
while read -r data; do
  order omar "$data"
  [ $paid = 0 ] || no "The order $data is accepted, and the customer pays $paid euros. The shop sells from 0 to 20 pieces of each product."
  case $code in 4??) ;; 5??) no "The order $data makes the shop fail ($code). The visitor has written something impossible: that is a 400.";; *) no "The order $data gets $code, as if it were good. The shop sells from 0 to 20 pieces of each product.";; esac
done <<'X'
cable=-1
lamp=1&cable=-3
station=1&cable=-187
station=1&cable=-190
lamp=-2&cable=7
station=-1
cable=21
station=21
lamp=1000000
cable=214748365
cable=429496730
cable=-2147483648
cable=many
X
echo "The shop sells from 0 to 20 pieces of each product, and says no to everything else."
