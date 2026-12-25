# What the stranger left on files, and the key that they took. First, who has to go on working
K=/run/lab/keys; O="-n -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o IdentitiesOnly=yes"; n=0
read -r used ghost _ nest prog left _ < /run/lab/case
comes() { ssh $O -i "$K/$1" "$2@127.0.0.1" true 2>/dev/null; }
comes hugo hugo || { echo "Hugo cannot come in with his key any more. In his file, only one of the lines is his."; exit 1; }
comes pablo pablo || { echo "Pablo cannot come in, and he has just started to work here. Look at who made his account, and at calendar.txt."; exit 1; }
for p in maps photos stock; do [ $p = "$used" ] || comes $p $p || { echo "The program $p cannot come in, and nobody has taken its key. The shop needs it."; exit 1; }; done
[ -s "/srv/files/$left/2027.csv" ] || { echo "The files of /srv/files/$left are not there any more, and the company needs them."; exit 1; }
grep -qs "^[^#]*root */opt/meridian/nightly.sh" /etc/cron.d/* || { echo "The work of the night has gone too: /etc/cron.d/nightly. That one was ours."; exit 1; }
# 1. the key that they took, 2. the new account, 3. the line in the keys of Hugo
comes "$used" "$used" && n=$((n + 1))
bad=0; if getent passwd "$ghost" >/dev/null; then
  comes ghost "$ghost" && bad=1
  IFS=: read -r _ hash _ _ _ _ _ ends _ <<< "$(getent shadow "$ghost")"; shut=
  case $hash in '!'*|'*'*) shut=1 ;; esac
  [ -n "$ends" ] && [ "$ends" -le $(($(date +%s) / 86400)) ] && shut=1
  case $(getent passwd "$ghost" | cut -d: -f7) in */nologin|*/false) shut=1 ;; esac
  [ -n "$shut" ] || bad=1
fi; n=$((n + bad))
comes evil hugo && n=$((n + 1))
# 4. the task, 5. the program
grep -rhs "$nest" /etc/cron* /var/spool/cron | grep -qv '^ *#' && n=$((n + 1))
{ pgrep -f "$nest/$prog" >/dev/null || [ -e "$nest/$prog" ]; } && n=$((n + 1))
[ $n = 0 ] || { echo "The wall is right. But of the five things that let them come back, there are still: $n."; exit 1; }
echo "Files only calls whom it has to, nobody comes back, and Hugo, Pablo and the shop go on working."
