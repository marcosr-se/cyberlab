T=http://localhost; F=/srv/site/private/password.txt; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; cd "$D" || exit 1
no() { echo "$*"; exit 1; }
secret() { grep -qE 'FLAG|calendar\.(machine|password)|inside\.lantern' "$1"; }
login() { rm -f jar; curl -s -m 10 -o /dev/null -c jar --data-urlencode "user=$1" --data-urlencode "password=$2" $T/login; curl -s -m 10 -b jar $T/console > page; grep -q 'FLAG' page; }

# Normal use first
for p in / /manual /console; do [ "$(curl -s -m 10 -o /dev/null -w '%{http_code}' $T$p)" = 200 ] || no "The page $p does not work now. The site must keep working."; done
[ -f $F ] || no "There is no $F. The site must take the password from there, so that the administrator can read it. Did you run restart-site?"
new=$(head -1 $F | tr -d '\r')
[ "$new" = lantern-200 ] && no "The password in $F is the one of the manual, and everybody has the manual."
[ ${#new} -ge 10 ] || no "The password in $F is too short: somebody will guess it. Use 10 characters or more."
login admin "$new" || no "The administrator cannot enter the console with the password of $F. Run restart-site after the change, and try it yourself."
code=$(curl -s -m 10 -b jar -o mine -w '%{http_code}' $T/status)
case $code in 5??) no "/status fails when the administrator opens it.";; esac

# Then the doors that came open
for w in lantern-200 "lantern-200 " LANTERN-200 "" admin null; do login admin "$w" && no "Somebody can still enter the console with the password \"$w\"."; done
curl -s -m 10 -o /dev/null -c jar -d user=admin $T/login; curl -s -b jar $T/console | grep -q FLAG && no "Somebody can enter the console without any password."
try() { curl -s -m 10 "$@" > page; secret page && no "Somebody who has not logged in can still read the settings in /status."; }
try -i $T/status; try "$T/status?user=admin"; try "$T/status?session=admin"; try -d user=admin $T/status
for c in "session=x" "session=admin" "session=null" "session=" "user=admin" "admin=true"; do try -b "$c" $T/status; done
curl -s -m 10 -o /dev/null -c jar -d "user=admin&password=wrong" $T/login; try -b jar $T/status
echo "The console has its own password now, and nobody from the street can read the settings."
