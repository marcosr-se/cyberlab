r=/home/student/rules; d=$(mktemp -d); chmod 755 "$d"; n=0
[ -f $r/leak.yml ] || { echo "I cannot find ~/rules/leak.yml."; exit 1; }
row() { printf "{\"id\": \"%s\", " "$1"; shift; printf "%s}\n" "$*"; }
# ids that start with BAD must be found, and the others must not
got=""
try() { chmod 644 "$d/log"; got=$(setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 20 sigma-try --ids $r/leak.yml "$d/log" 2>&1) || { echo "$got"; exit 1; }
  for id in $(grep -oE "\"id\": \"BAD[^\"]*" "$d/log" | cut -d"\"" -f4); do grep -qx "$id" <<< "$got" || { echo "It misses this one:"; grep "\"$id\"" "$d/log" | cut -d" " -f3-; exit 1; }; done
  for id in $(grep -oE "\"id\": \"ok[^\"]*" "$d/log" | cut -d"\"" -f4); do grep -qx "$id" <<< "$got" && { echo "It warns about this one, and it is normal:"; grep "\"$id\"" "$d/log" | cut -d" " -f3-; exit 1; }; done; true; }
proc() { row "$1" "\"time\": \"t\", \"host\": \"srv-01\", \"user\": \"$2\", \"parent\": \"$3\", \"program\": \"$4\", \"command\": \"$5\""; }
web() { row "$1" "\"time\": \"t\", \"address\": \"192.0.2.7\", \"method\": \"GET\", \"page\": \"$2\", \"status\": $3"; }
{ web ok1 / 200; web ok2 /docs/backup-guide 200; web ok3 /dump.sql 404; web ok4 /downloads/catalogue.zip 200; web ok5 /downloads/2027/prices.zip 200; web ok6 /site.zip 403
  web BAD1 /old.zip 200; web BAD2 /a/b/customers.sql 200; web BAD3 /app.bak 200; web BAD4 /private/downloads/all.zip 200; } > "$d/log"
try; echo "It finds the four files that should not leave, and nothing else."
