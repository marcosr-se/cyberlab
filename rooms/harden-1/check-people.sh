gone=$(cat /run/lab/name)
visudo -c 2>&1 | grep -qi "syntax error" && { echo "There is a mistake in the rules of sudo. «visudo -c» says in which file and line."; exit 1; }
[ -f "/home/$gone/drawings/first-lamp.txt" ] || { echo "The drawings of $gone are not there any more, and the company needs them. Close the account, but keep the files."; exit 1; }
if id "$gone" >/dev/null 2>&1; then
  ssh -n -i /run/lab/gone -o BatchMode=yes -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR "$gone@127.0.0.1" true >/dev/null 2>&1 \
    && { echo "Somebody has just logged in as $gone, with the key of an old laptop. A locked password does not stop a key."; exit 1; }
  IFS=: read -r _ hash _ _ _ _ _ ends _ <<< "$(getent shadow "$gone")"; shell=$(getent passwd "$gone" | cut -d: -f7)
  case $hash in '!'*|'*'*) locked=1 ;; esac
  [ -n "$ends" ] && [ "$ends" -le $(($(date +%s) / 86400)) ] && locked=1
  case $shell in */nologin|*/false) locked=1 ;; esac
  [ -n "$locked" ] || { echo "The key of $gone does not work, but the password does. It would open the door on the day that somebody turns passwords on again."; exit 1; }
fi
for c in "cat /etc/shadow" bash "nano /etc/sudoers.d/ada" "station disable website" "station restart ssh" "station enable $(cut -d' ' -f1 /run/lab/old)"; do
  sudo -n -l -U ada $c >/dev/null 2>&1 && { echo "Ada does her work, but as root she can also run «${c}». If somebody steals her key, the thief can do it too."; exit 1; }
done
echo "Ada restarts the website and nothing else. $gone cannot get in, with a password or with a key."
