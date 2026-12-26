cd /home/student/leak
echo "twins=$(cut -d':' -f2 users.txt | sort | uniq -c | sort -nr | head -1 | awk '{print $1}')"
d=$(mktemp -d)
cat > "$d/weak.py" <<'T'
import hashlib

table = {}
for line in open("common.txt"):
    word = line.strip()
    table[hashlib.sha256(word.encode()).hexdigest()] = word

for line in open("users.txt"):
    user, record = line.strip().split(":")
    if record in table:
        print(user)
T
echo "danger=$(python3 "$d/weak.py" | wc -l | tr -d ' ')"
echo "staff=$(python3 "$d/weak.py" | grep staff)"
echo "salt=$((1000 * 200))"
cat > "$d/slow.py" <<'T'
import hashlib

user, kind, rounds, salt, record = open("slow.txt").read().strip().split(":")
for line in open("common.txt"):
    word = line.strip()
    guess = hashlib.pbkdf2_hmac("sha256", word.encode(), bytes.fromhex(salt), int(rounds)).hex()
    if guess == record:
        print(word)
        break
T
echo "tester=$(python3 "$d/slow.py")"
echo "length=$((95 ** 8 / 20000000000 / 86400)) 102"; echo "policy=346215"; echo "report=nina tom leo"
