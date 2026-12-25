cd ~/meridian
echo "missing=D"
echo "silent=$(for f in web-access web-auth files-auth files-cron logs-auth flows; do echo "$(tail -1 1-before/records/$f.log | cut -c1-10) $f.log"; done | sort | head -1 | cut -d' ' -f2)"
# The first conversation from web to files, with the two clocks
cat > ~/clock.py <<'T'
import sys
from datetime import datetime, timedelta
shape = "%Y-%m-%d %H:%M:%S"
read = lambda t: datetime.strptime(t.replace("T", " ").replace("Z", ""), shape)
if sys.argv[1] == "less": print(read(sys.argv[2]) - timedelta(minutes=int(sys.argv[3])))
else: print(int((read(sys.argv[2]) - read(sys.argv[1])).total_seconds() // int(sys.argv[3])))
T
utc=$(grep ' web files 22 ' 1-before/records/flows.log | head -1 | cut -d' ' -f1,2); own=$(grep Accepted 1-before/records/files-auth.log | head -1 | cut -d' ' -f1,2)
ahead=$(python3 ~/clock.py "$utc" "$own" 60); echo "clock=$ahead"
# Who packed the files, when that person came in, and who had just come in to web
cd 2-case
pack=$(grep sudo: files-auth.log | grep 'tar -czf /var/tmp'); used=$(echo "$pack" | cut -d' ' -f5); echo "second=$used"
at=$(grep "Accepted publickey for $used " files-auth.log | awk -v p="$(echo "$pack" | cut -d' ' -f1,2)" '$1" "$2 < p' | tail -1 | cut -d' ' -f1,2)
at=$(python3 ~/clock.py less "$at" "$ahead"); echo "$at" >&2
evil=$(grep Accepted web-auth.log | sed 's/T/ /; s/Z / /' | awk -v p="$at" '$1" "$2 < p' | tail -1 | grep -oE 'from [0-9.]+' | cut -d' ' -f2)
first=$(grep "from $evil " web-auth.log | grep Accepted | head -1 | cut -d' ' -f1 | tr T ' ' | tr -d Z); echo "since=$first"
if [ "$(grep "from $evil " web-auth.log | grep -c Failed)" -ge 10 ]; then echo "how=A"
elif [ "$(grep " $evil POST /login 401" web-access.log | wc -l)" -ge 10 ]; then echo "how=B"
elif grep " $evil GET /old/" web-access.log | grep -q ' 200 '; then echo "how=C"; fi
# To whom files sends things, without the ones of README.txt
echo "much=$(grep ' files ' flows.log | grep ' 443 ' | awk '$3 == "files" {print $4, $7}' | while read -r a n; do grep -q "files to $a," ../1-before/README.txt || echo "$n"; done | awk '{t += $1} END {printf "%d\n", t}')"
echo "order=DBFA"
echo "time=$(python3 ~/clock.py "$first" "2027-11-18 08:12:00" 3600)"
echo "law=2027-11-21 08:12"
