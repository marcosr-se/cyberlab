# New customers: normal use first, then the file.
F=/srv/site/users.txt; W=http://localhost
enter() { curl -s -m 20 --data-urlencode "user=$1" --data-urlencode "password=$2" $W/login | grep -q "Hello, $1<"; }
join() { curl -s -m 20 -o /dev/null -w '%{http_code}' --data-urlencode "user=$1" --data-urlencode "password=$2" $W/register; }
record() { grep "^$1:" $F | cut -d':' -f2-; }
no() { echo "$1"; exit 1; }
enter mia mia-Bird-27 || no "Mia registered years ago, and now she cannot log in. The old customers must still get in."
enter mia mia-Bird-28 && no "Mia's account opens with a wrong password."
a=check-$RANDOM$RANDOM; b=check-$RANDOM$RANDOM; p="same-Boat-$RANDOM"
for u in $a $b; do [ "$(join $u "$p")" = 200 ] || no "A new customer cannot register."; done
[ -n "$(record $a)" ] && [ -n "$(record $b)" ] || no "Two people have registered, and they are not in $F."
[ "$(join $a another-Boat-1)" = 200 ] && no "Somebody can register again with a name that exists, and take that account."
python3 - "$p" "$(record $a)" "$(record $b)" <<'P' || exit 1
import hashlib, re, sys
password, *records = sys.argv[1:]
def no(why): print(why); sys.exit(1)
if records[0] == records[1]:
    fast = not records[0].startswith("pbkdf2")
    no("Two new customers have the same password, and their records in users.txt are the same. " + ("The shop still keeps the fast hash. (If you have already changed App.java, run restart-site.)" if fast else "They have the same salt."))
salts = []
for r in records:
    m = re.fullmatch(r"pbkdf2:(\d+):([0-9a-f]*):([0-9a-f]+)", r, re.I)
    if not m: no("A new record should look like pbkdf2:rounds:salt:hash. This one does not: " + r[:60])
    rounds, salt, kept = int(m[1]), bytes.fromhex(m[2]), m[3].lower()
    if rounds < 100000: no(f"The new records have {rounds} rounds. Here, 100000 or more.")
    if len(salt) < 8 or not any(salt): no("The salt of the new records is empty or too short.")
    if hashlib.pbkdf2_hmac("sha256", password.encode(), salt, rounds, len(kept) // 2).hex() != kept: no("The hash of a new record is not the PBKDF2 of that password, with that salt and those rounds.")
    salts.append(salt)
if salts[0] == salts[1]: no("Two new customers have the same salt.")
P
grep -q "$p" $F && no "The password itself is in users.txt."
start=$(date +%s)
for u in $a $b; do enter $u "$p" || no "A new customer registers and then cannot log in. Does fits() know which kind of record it has in its hands?"; done
[ $(($(date +%s) - start)) -gt 10 ] && no "It works, but a login takes more than five seconds. Choose fewer rounds."
for w in "${p}x" "${p%?}" "" "Same${p#same}" "$(record $a)"; do enter $a "$w" && no "The account of a new customer opens with a wrong password."; done
enter nobody-here "$p" && no "Somebody who never registered can log in."
echo "Two customers with the same password have records with nothing in common, and everybody can log in."
