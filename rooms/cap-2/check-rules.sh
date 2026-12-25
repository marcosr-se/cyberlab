r=/home/student/meridian/1-before/rules; d=$(mktemp -d); chmod 755 "$d"
row() { printf "{\"id\": \"%s\", " "$1"; shift; printf "%s}\n" "$*"; }
proc() { row "$1" "\"time\": \"t\", \"host\": \"$2\", \"user\": \"$3\", \"parent\": \"$4\", \"program\": \"$5\", \"command\": \"$6\""; }
# ids that start with BAD must be found, and the others must not
try() { [ -f "$r/$1" ] || { echo "I cannot find ~/meridian/1-before/rules/$1."; exit 1; }
  chmod 644 "$d/log"; got=$(setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 20 sigma-try --ids "$r/$1" "$d/log" 2>&1) || { echo "$1: $got"; exit 1; }
  for id in $(grep -oE "\"id\": \"BAD[^\"]*" "$d/log" | cut -d"\"" -f4); do grep -qx "$id" <<< "$got" || { echo "$1 misses this one:"; grep "\"$id\"" "$d/log" | cut -d" " -f5-; exit 1; }; done
  for id in $(grep -oE "\"id\": \"ok[^\"]*" "$d/log" | cut -d"\"" -f4); do grep -qx "$id" <<< "$got" && { echo "$1 warns about this one, and it is normal:"; grep "\"$id\"" "$d/log" | cut -d" " -f5-; exit 1; }; done; true; }
J=/usr/bin/java; N=/opt/meridian/nightly.sh; P=/opt/shop/small-photos.sh
{ proc ok1 web www $J /bin/sh "sh -c $P"; proc ok2 web www $J /usr/bin/convert "convert map-3.png small.png"; proc ok3 files root /usr/sbin/cron /bin/sh "sh -c 'run-parts /etc/cron.hourly'"; proc ok4 web hugo /bin/bash /bin/bash "bash notes.sh"
  proc BAD1 web www $J /bin/sh "sh -c id"; proc BAD2 web www $J /bin/bash "bash -c 'cat /etc/passwd'"; proc BAD3 web www $J /bin/sh "sh -c '$P; id'"; proc BAD4 web www $J /bin/sh "sh -c 'ls /; $P'"; proc BAD5 web www $J /bin/sh "sh -c /tmp$P"; } > "$d/log"
try shell.yml
{ proc ok1 files root $N /usr/bin/tar "tar -czf /srv/copies/orders.tgz /srv/files/orders"; proc ok2 files elena /bin/bash /usr/bin/tar "tar -czf notes.tgz /home/elena/notes"; proc ok3 files elena /bin/bash /usr/bin/ls "ls -la /srv/files"; proc ok4 files hugo /bin/bash /usr/bin/tar "tar -tzf notes.tgz"
  proc BAD1 files root /usr/bin/sudo /usr/bin/tar "tar -czf /var/tmp/a.tgz /srv/files/invoices"; proc BAD2 files root /bin/bash /usr/bin/tar "tar -czf b.tgz /srv/files/customers"; proc BAD3 files maps /bin/sh /usr/bin/tar "tar -cf /tmp/c.tar /srv/files/orders"
  proc BAD4 files root /tmp$N /usr/bin/tar "tar -czf d.tgz /srv/files/orders"; proc BAD5 files root /bin/bash /usr/bin/tar "tar -czf /srv/copies/e.tgz /srv/files/orders"; } > "$d/log"
try pack.yml
echo "Both rules find what is new, and they are quiet on a normal day."
