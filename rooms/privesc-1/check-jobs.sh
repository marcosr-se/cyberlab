# What root runs at night: nobody else can put a word in it, and the work is done
N=/opt/lantern/nightly.sh; old=$(cat /run/lab/jobs); mark=/run/lab/climbed; rm -f $mark
[ -x $N ] && grep -q '^[^#]*root *'$N /etc/cron.d/nightly || { echo "The night of root has to go on: /etc/cron.d/nightly and $N."; exit 1; }
for p in ada leo nina tom mia; do
  for f in /etc/cron.d /etc/cron.d/nightly /opt/lantern $(find /opt/lantern "$old" 2>/dev/null); do
    [ -d "$f" ] && { runuser -u $p -- bash -c "echo 'touch $mark' > '$f/zz-check.sh'" 2>/dev/null && { made="$f/zz-check.sh"; who=$p; break 2; }; continue; }
    grep -qF "$(basename "$f")" <<< "$(cat $N /etc/cron.d/nightly; ls "$old" 2>/dev/null)" && runuser -u $p -- test -w "$f" && { echo "$p can still change $f, and root runs it at night."; exit 1; }
  done
done
rm -f /var/lib/lantern/orders.txt; bash $N >/dev/null 2>&1; rm -f "$made"
case $made in /etc/cron.d/*|/opt/lantern/zz*) echo "$who can write new files in ${made%/*}, which belongs to root."; exit 1 ;; esac
[ -e $mark ] && { rm -f $mark; echo "As $who, I have left a small job in ${made%/*}, and root has run it."; exit 1; }
[ "$(cat /var/lib/lantern/orders.txt 2>/dev/null)" = 3 ] || { echo "After the night, nobody has counted the orders: /var/lib/lantern/orders.txt. The small jobs have to be done as before."; exit 1; }
echo "Root runs only what root has written, and the orders are counted."
