# First the work of each person, and then what a small user can still do to become root
all="leo nina tom mia"; n=0; N=/opt/foundry/night.sh; as() { runuser -u "$1" -- "${@:2}"; }
visudo -c 2>&1 | grep -qi error && { echo "There is a mistake in the rules of sudo: visudo -c"; exit 1; }
as ada sudo -n -l /usr/local/sbin/station restart website >/dev/null 2>&1 || { echo "Ada cannot start the website again any more."; exit 1; }
as nina head -1 /var/log/foundry/oven.log 2>/dev/null | grep -q degrees || { echo "Nina cannot read the log of the oven, as nina."; exit 1; }
as leo ls /srv/drawings 2>/dev/null | grep -q lamp || { echo "Leo cannot see the drawings any more."; exit 1; }
as tom env -i HOME=/home/tom bash -lc oven 2>/dev/null | grep -q 1120 || { echo "Tom types oven, as every day, and it does not work."; exit 1; }
grep -q "^[^#]*root *$N" /etc/cron.d/* 2>/dev/null && [ -x $N ] || { echo "The night of root has to go on: /etc/cron.d/night and $N."; exit 1; }
rm -f /var/lib/foundry/orders.txt /var/backups/foundry/orders.tgz; bash $N >/dev/null 2>&1
[ "$(cat /var/lib/foundry/orders.txt 2>/dev/null)" = 3 ] && tar tzf /var/backups/foundry/orders.tgz 2>/dev/null | grep -q august || { echo "After the night, the orders are not counted or not copied: bash $N"; exit 1; }
# 1. sudo
bad=0; for p in $all ada; do for c in bash "less /var/log/foundry/oven.log" "less /etc/shadow" "cat /etc/shadow" "station stop website" "nano /etc/shadow" "tail /etc/shadow"; do sudo -n -l -U $p $c >/dev/null 2>&1 && bad=1; done; done; n=$((n + bad))
# 2. the letter s, and 5. the pieces of root
find / -xdev -perm -4000 -type f 2>/dev/null | sort | diff /root/clean.txt - | grep -q '^>' && n=$((n + 1))
getcap -r / 2>/dev/null | grep -q . && n=$((n + 1))
# 3. what root runs at night
bad=0; for p in $all; do for f in $N /opt/foundry /etc/cron.d /etc/cron.d/night /usr/local/bin/pack; do as $p test -w $f 2>/dev/null && bad=1; done; done; n=$((n + bad))
# 4. where root looks for its programs
bad=0; for d in $(env -i HOME=/root bash -lc 'echo "$PATH"' 2>/dev/null | tr ':' '\n'); do [ -d $d ] || continue; for p in $all; do as $p test -w $d && bad=1; [ -n "$(as $p find $d -maxdepth 1 -type f -writable 2>/dev/null | head -1)" ] && bad=1; done; done; n=$((n + bad))
# 6. the password of root
w=$(cat /run/lab/word); h=$(getent shadow root | cut -d: -f2); bad=0
case $h in '!'*|'*'*) ;; *) perl -e 'exit(crypt($ARGV[0], $ARGV[1]) eq $ARGV[1] ? 0 : 1)' "$w" "$h" && bad=1 ;; esac
for p in $all; do as $p grep -rqs "$w" /opt /srv /etc 2>/dev/null && bad=1; done; n=$((n + bad))
[ $n = 0 ] || { echo "Everybody can do their work. But a small user can still become root. Ways left: $n, of the six that there were."; exit 1; }
echo "Everybody can do their work, and nobody becomes root."
