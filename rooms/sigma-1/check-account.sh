r=/home/student/rules; d=$(mktemp -d); chmod 755 "$d"; n=0
[ -f $r/account.yml ] || { echo "I cannot find ~/rules/account.yml."; exit 1; }
row() { printf "{\"id\": \"%s\", " "$1"; shift; printf "%s}\n" "$*"; }
# ids that start with BAD must be found, and the others must not
got=""
try() { chmod 644 "$d/log"; got=$(setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 20 sigma-try --ids $r/account.yml "$d/log" 2>&1) || { echo "$got"; exit 1; }
  for id in $(grep -oE "\"id\": \"BAD[^\"]*" "$d/log" | cut -d"\"" -f4); do grep -qx "$id" <<< "$got" || { echo "It misses this one:"; grep "\"$id\"" "$d/log" | cut -d" " -f3-; exit 1; }; done
  for id in $(grep -oE "\"id\": \"ok[^\"]*" "$d/log" | cut -d"\"" -f4); do grep -qx "$id" <<< "$got" && { echo "It warns about this one, and it is normal:"; grep "\"$id\"" "$d/log" | cut -d" " -f3-; exit 1; }; done; true; }
proc() { row "$1" "\"time\": \"t\", \"host\": \"srv-01\", \"user\": \"$2\", \"parent\": \"$3\", \"program\": \"$4\", \"command\": \"$5\""; }
web() { row "$1" "\"time\": \"t\", \"address\": \"192.0.2.7\", \"method\": \"GET\", \"page\": \"$2\", \"status\": $3"; }
{ proc ok1 root /opt/hr/sync.sh /usr/sbin/useradd "useradd -m ana"; proc ok2 mia /bin/bash /usr/bin/ls "ls -la"
  proc BAD1 root /bin/bash /usr/sbin/useradd "useradd -m ghost"; proc BAD2 root /usr/bin/python3 /usr/sbin/useradd "useradd -m new-colleague-12"; proc BAD3 www /bin/sh /usr/sbin/useradd "useradd x"
  proc BAD4 root /bin/bash /usr/sbin/useradd "useradd -c /opt/hr/sync.sh y"; proc BAD5 root /tmp/opt/hr/sync.sh /usr/sbin/useradd "useradd z"; } > "$d/log"
try; echo "Quiet with Human Resources, and it still warns about everybody else."
