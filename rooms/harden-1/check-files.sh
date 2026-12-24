task=$(cat /run/lab/task); gone=$(cat /run/lab/name); c=/etc/cron.d/$task; copy=/var/backups/lantern/stock.csv; key=/etc/lantern/stock.key
as() { local u=$1; shift; setpriv --reuid "$u" --regid "$(id -g "$u")" --init-groups "$@"; }
# the work of every day
[ -f $c ] || { echo "The scheduled task $c is not there any more. The company needs that copy."; exit 1; }
s=$(grep -v '^#' $c | grep -oE '/[^ ]+' | grep "$task" | head -1)
[ -n "$s" ] && [ -x "$s" ] || { echo "Root cannot run the script of the task any more. It has to go on working."; exit 1; }
rm -f $copy; "$s" >/dev/null 2>&1; [ -s $copy ] || { echo "The script runs, but it does not make the copy of the stock any more."; exit 1; }
for _ in 1 2 3 4 5 6; do curl -s -m 4 http://localhost/ | grep -q "Lamps left" && ok=1 && break; sleep 1; done
[ -n "$ok" ] || { echo "The website cannot ask the stock any more. Both run as the user www, and they have to read $key."; exit 1; }
# the attack, as three different people
for u in nobody ada "$gone"; do
  id "$u" >/dev/null 2>&1 || continue
  as $u test -w "$s" && { echo "$u can still change $s, and root runs it every two minutes."; exit 1; }
  as $u test -w "$(dirname "$s")" && { echo "$u cannot change $s, but can delete it and put another one in its place: look at its folder."; exit 1; }
  as $u test -w $c && { echo "$u can change $c, and say what root runs."; exit 1; }
  as $u test -r $key && { echo "$u can still read the secret in $key."; exit 1; }
done
echo "The copy is made, the website works, and only root and the website touch those files."
