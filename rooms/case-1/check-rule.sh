r=/home/student/queue/rule; d=$(mktemp -d); chmod 755 "$d"
[ -f $r/packed.yml ] || { echo "I cannot find ~/queue/rule/packed.yml."; exit 1; }
new=$(grep 'program of the copies moves' /home/student/queue/changes.csv | sed 's/.* to //'); [ -n "$new" ] || { echo "The line of the copies is not in changes.csv any more. Press Reset."; exit 1; }
proc() { printf '{"id": "%s", "time": "t", "host": "%s", "user": "%s", "parent": "%s", "program": "%s", "command": "%s"}\n' "$@"; }
{ for h in files panel shop-db mail-1; do proc "ok-$h" $h svc-copies "$new" /usr/bin/tar "tar -czf /srv/safe/$h-04.tgz /srv/$h"; done
  proc ok-list files ada /bin/bash /usr/bin/tar "tar tzf /srv/safe/files-04.tgz"; proc ok-ls panel leo /bin/bash /usr/bin/ls "ls -la"
  proc BAD1 panel svc-copies /bin/bash /usr/bin/tar "tar -czf /tmp/.x.tgz /srv/panel/orders"; proc BAD2 shop-db root /usr/bin/python3 /usr/bin/tar "tar -czf /tmp/y.tgz /srv/shop-db"
  proc BAD3 files svc-copies /bin/sh /usr/bin/tar "tar -czf /srv/safe/files-05.tgz /srv/files"; proc BAD4 panel svc-copies "/tmp$new" /usr/bin/tar "tar -czf /srv/safe/z.tgz /srv/panel"
  proc BAD6 shop-db root /opt/shop/tool.sh /usr/bin/tar "tar -czf /tmp/w.tgz /srv/shop-db"; proc BAD5 mail-1 leo /bin/bash /usr/bin/tar "tar -czf /home/leo/$new.tgz /srv/mail-1"; } > "$d/log"; chmod 644 "$d/log"
got=$(setpriv --reuid student --regid student --init-groups env HOME=/home/student timeout 20 sigma-try --ids $r/packed.yml "$d/log" 2>&1) || { echo "$got"; exit 1; }
for h in files panel shop-db mail-1; do grep -qx "ok-$h" <<< "$got" && { echo "It still warns about the program of the copies, on the machine $h."; exit 1; }; done
for i in ok-list ok-ls; do grep -qx $i <<< "$got" && { echo "It warns about something that packs nothing:"; grep "\"$i\"" "$d/log" | sed 's/.*"command": //; s/}$//'; exit 1; }; done
for i in 1 2 3 4 5 6; do grep -qx "BAD$i" <<< "$got" || { echo "Your rule does not see this one, and somebody should. Is the exception too wide?"; grep "\"BAD$i\"" "$d/log" | sed 's/.*"host"/"host"/; s/}$//'; exit 1; }; done
echo "The copies are quiet on the four machines, and anybody else who packs files is seen."
