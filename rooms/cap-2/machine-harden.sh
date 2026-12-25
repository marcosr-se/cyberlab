# First the work of each person, and then what is still open. As root, on files
K=/run/lab/keys; O="-n -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o IdentitiesOnly=yes"; N=/opt/meridian/nightly.sh; T=/usr/local/sbin/station; n=0
as() { runuser -u "$1" -- "${@:2}"; }
visudo -c 2>&1 | grep -qi "syntax error" && { echo "There is a mistake in the rules of sudo: visudo -c"; exit 1; }
ssh $O -i $K/hugo hugo@127.0.0.1 true 2>/dev/null || { echo "Hugo cannot come in with his key any more. Look at SSH with: sshd -t"; exit 1; }
if [ ! -e /run/lab/later ]; then for p in maps photos stock; do ssh $O -i $K/$p $p@127.0.0.1 sudo -n true 2>/dev/null || { echo "The program $p of the shop cannot do its work any more. README.txt asks you to leave it until December."; exit 1; }; done; fi
sudo -n -l -U elena $T restart tasks >/dev/null 2>&1 || { echo "Elena cannot restart the scheduled tasks any more: sudo $T restart tasks"; exit 1; }
grep -qs "^[^#]*root *$N" /etc/cron.d/* && [ -x $N ] || { echo "The work of the night has to go on: /etc/cron.d/nightly and $N."; exit 1; }
rm -f /var/lib/meridian/count.txt; $N >/dev/null 2>&1 </dev/null; [ -s /var/lib/meridian/count.txt ] || { echo "The night does not count the files any more: $N"; exit 1; }
# 1. SSH
bad=0; ssh $O -o PreferredAuthentications=none hugo@127.0.0.1 true 2>&1 | grep -qE 'password|keyboard' && bad=1
[ "$(sshd -T 2>/dev/null | sed -n 's/^permitrootlogin //p')" = no ] || bad=1; n=$((n + bad))
# 2. what root runs at night
bad=0; for p in nobody elena maps; do for f in $N /opt/meridian /etc/cron.d /etc/cron.d/nightly; do as $p test -w $f 2>/dev/null && bad=1; done; done; n=$((n + bad))
# 3. what Elena may do
bad=0; for c in bash "cat /etc/shadow" "nano /etc/shadow" "$T stop ssh" "$T restart ssh" "$T disable tasks" "$N"; do sudo -n -l -U elena $c >/dev/null 2>&1 && bad=1; done; n=$((n + bad))
[ $n = 0 ] || { echo "Everybody can do their work. But of the three things that were open, there are still: $n. (If you have changed the file of SSH, has it started again?)"; exit 1; }
echo "Everybody can do their work, and the three things are closed."
