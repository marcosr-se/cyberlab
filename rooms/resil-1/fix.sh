cd /home/student/fire
for f in $(ls copies/*.tgz | sort -r); do tar tzf $f > /dev/null 2>&1 && [ "$(tar xzOf $f orders.csv 2>/dev/null | tail -1 | cut -d, -f1)" = END ] && break; done
tar xzf $f -C shop
cat > backup.sh <<'B'
#!/bin/bash
day=$(date +%F)
copy=~/fire/copies/$day.tgz
if tar czf $copy -C ~/fire/shop orders.csv customers.csv shop.conf && tar xzOf $copy orders.csv | tail -1 | grep -q "^END"; then
  echo "$day 03:00 backup OK" >> ~/fire/copies/backup.log
else
  echo "$day 03:00 backup FAILED" >> ~/fire/copies/backup.log
  exit 1
fi
B
