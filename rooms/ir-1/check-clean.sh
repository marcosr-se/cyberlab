read -r svc ghost < /run/lab/names
key() { cut -d' ' -f2 "/run/lab/$1.pub"; }
id "$svc" >/dev/null 2>&1 || { echo "The account $svc has to stay: a program of the company needs it."; exit 1; }
grep -qF "$(key ada)" /root/.ssh/authorized_keys 2>/dev/null || { echo "Ada's key is no longer there. You have left her outside her own server."; exit 1; }
curl -s -m 4 http://localhost/ | grep -q "Lantern Supplies" || { echo "The shop does not answer. Cleaning must not stop the business."; exit 1; }
left=0; miss() { left=$((left + 1)); }
getent passwd "$ghost" >/dev/null && miss
grep -qF "$(key evil)" /root/.ssh/authorized_keys && miss
grep -rqs "/var/tmp/.cache" /etc/cron* /var/spool/cron && miss
{ pgrep -f /var/tmp/.cache/helper >/dev/null || [ -e /var/tmp/.cache/helper ]; } && miss
[ $left = 0 ] || { echo "Out of the four things, $left still there. Go back to your list, and look at «ps aux | grep /var/tmp» too."; exit 1; }
echo "Account, key, scheduled task and program: all four are out, and Ada can still get in."
