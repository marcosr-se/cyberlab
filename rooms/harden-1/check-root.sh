# On the server: would root get in, even with a good key?
read -r old _ < /run/lab/old; d=$(mktemp -d); f=/root/.ssh/authorized_keys
ssh-keygen -q -t ed25519 -N '' -C check -f "$d/k"
[ -d /root/.ssh ] || { mkdir -m 700 /root/.ssh; new=1; }
[ -f $f ] && cp -p $f "$d/before"
{ echo; cat "$d/k.pub"; } >> $f; chmod 600 $f
ssh -n -i "$d/k" -o BatchMode=yes -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR root@127.0.0.1 true 2>/dev/null; entered=$?
if [ -f "$d/before" ]; then cp -p "$d/before" $f; else rm -f $f; fi
[ -z "$new" ] || rmdir /root/.ssh 2>/dev/null
rm -rf "$d"
[ $entered = 0 ] && { echo "Passwords are closed, but root can still log in with a key. The list says that nobody logs in as root."; exit 1; }
[ -x "/etc/station/services/$old" ] && { echo "Nobody can reach the service $old from outside, but it is still on. Nobody uses it: turn it off."; exit 1; }
[ -x /etc/station/services/tasks ] && pgrep -x cron >/dev/null || { echo "The doors are right, but the scheduled tasks have stopped, and the server needs them."; exit 1; }
echo "From outside: the website, and SSH for whoever has the key. Nothing else."
