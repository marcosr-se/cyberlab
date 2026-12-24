# Old customers: their record is renewed when they log in, and only then.
F=/srv/site/users.txt; W=http://localhost
enter() { curl -s -m 20 --data-urlencode "user=$1" --data-urlencode "password=$2" $W/login | grep -q "Hello, $1<"; }
join() { curl -s -m 20 -o /dev/null -w '%{http_code}' --data-urlencode "user=$1" --data-urlencode "password=$2" $W/register; }
record() { grep "^$1:" $F | cut -d':' -f2-; }
no() { echo "$1"; exit 1; }
# The lab does what the attacker does: it looks for old records of very common passwords. Two of each.
pair=$(mktemp)
python3 - $F > "$pair" <<'P'
import hashlib, sys
words = "sunshine football princess iloveyou baseball superman butterfly password1 chocolate basketball computer michelle liverpool welcome1 whatever password".split()
table, found = {hashlib.sha256(w.encode()).hexdigest(): w for w in words}, {}
for line in open(sys.argv[1]):
    user, _, record = line.strip().partition(":")
    if record in table: found.setdefault(table[record], []).append(user)
for word, users in found.items():
    if len(users) > 1: print(users[0], users[1], word); break
P
read -r a b p < "$pair"
# After many tries there are no pairs left. Then Mia and Leo will do.
if [ -z "$a" ]; then
  enter mia mia-Bird-27 && enter leo leo-Lamp-58 || no "An old customer cannot log in."
  case "$(record mia) $(record leo)" in pbkdf2:*\ pbkdf2:*) echo "The old customers have new records."; exit 0;; *) no "Mia and Leo have logged in, and their records are still the old ones.";; esac
fi
before=$(record $a); lines=$(wc -l < $F)
enter $a "wrong-Boat-1" && no "The account of an old customer opens with a wrong password."
[ "$(record $a)" = "$before" ] || no "Somebody typed a wrong password for $a, and the record changed. Renew it only after a good login."
enter $a "$p" || no "$a, an old customer, cannot log in."
now=$(record $a)
[ "$now" = "$before" ] && no "$a has logged in, and the record in users.txt is still the old one."
enter $b "$p" || no "$b, an old customer, cannot log in."
python3 - "$p" "$now" "$(record $b)" <<'P' || exit 1
import hashlib, re, sys
password, *records = sys.argv[1:]
def no(why): print(why); sys.exit(1)
for r in records:
    m = re.fullmatch(r"pbkdf2:(\d+):([0-9a-f]*):([0-9a-f]+)", r, re.I)
    if not m: no("The renewed record should look like pbkdf2:rounds:salt:hash. This one does not: " + r[:60])
    rounds, salt, kept = int(m[1]), bytes.fromhex(m[2]), m[3].lower()
    if rounds < 100000 or len(salt) < 8 or not any(salt): no("The renewed record has too few rounds or no good salt.")
    if hashlib.pbkdf2_hmac("sha256", password.encode(), salt, rounds, len(kept) // 2).hex() != kept: no("The renewed record does not belong to the password that the customer has just typed.")
if records[0].split(":")[2] == records[1].split(":")[2]: no("Two renewed records have the same salt.")
P
enter $a "$p" && enter $b "$p" || no "An old customer logs in once, and the second time cannot."
for w in "${p}1" "" "$before"; do enter $a "$w" && no "After the change, the account of $a opens with a wrong password."; done
[ "$(wc -l < $F)" -eq "$lines" ] || no "users.txt has a different number of customers than before. Somebody has been lost or repeated."
n=check-$RANDOM$RANDOM; [ "$(join $n new-Boat-77)" = 200 ] && enter $n new-Boat-77 || no "A new customer cannot register and log in."
echo "The old customers log in as always, and leave with a new record."
