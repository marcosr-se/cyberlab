{ read -r _; read -r _; read -r _; read -r bad; } < /run/lab/case
for d in scales cutter printer; do
  l=/opt/$d/lib
  grep -q -x "$l" /etc/ld.so.conf.d/*.conf || { echo "$l is not in /etc/ld.so.conf.d any more, and that machine is in use. Its libraries are not found."; exit 1; }
  [ -f $l/lib$d.so.1 ] && runuser -u www -- cat $l/lib$d.so.1 >/dev/null 2>&1 || { echo "The programs cannot read $l/lib$d.so.1 any more. Reading has to work, for everybody."; exit 1; }
done
for l in $(cat /etc/ld.so.conf.d/*.conf | grep '^/opt'); do
  for p in "$l" "${l%/*}" "$l"/*; do
    [ -z "$(find "$p" -maxdepth 0 -perm -o+w)" ] || { echo "Everybody can still write in $p."; exit 1; }
    [ "$(stat -c %U "$p")" = root ] || { echo "$p belongs to $(stat -c %U "$p"), and the owner can always write there."; exit 1; }
    [ -z "$(find "$p" -maxdepth 0 -perm -g+w ! -group root)" ] || { echo "The group $(stat -c %G "$p") can write in $p."; exit 1; }
  done
done
echo "Only root puts libraries in $bad now, and the programs still find them."
