f=/etc/ssh/sshd_config
sshd -t 2>/dev/null || { echo "The settings of SSH have a mistake. This says where: sshd -t"; exit 1; }
of() { sshd -T 2>/dev/null | grep "^$1 " | cut -d' ' -f2; }
[ "$(of permitrootlogin)" = no ] && [ "$(of passwordauthentication)" = no ] || { echo "Before, root could not log in and there were no passwords. Now that has changed: put those two lines back at no."; exit 1; }
[ "$(of allowtcpforwarding)" = yes ] || { echo "You have closed AllowTcpForwarding, and tonight's copies will fail: they travel inside SSH. Read NOTES.txt again."; exit 1; }
n=$(of maxauthtries)
[ "$n" -le 4 ] || { echo "SSH still lets somebody fail $n times. Look at rule 5.2. If you have changed it, is there another line with the same name before it?"; exit 1; }
[ "$n" -ge 1 ] || { echo "With MaxAuthTries at $n, nobody can log in."; exit 1; }
[ "$(of x11forwarding)" = no ] || { echo "Windows still travel through SSH. Look at rule 5.3."; exit 1; }
[ "$(stat -c '%U' $f)" = root ] || { echo "The owner of $f has to be root."; exit 1; }
case $(stat -c %a $f) in 600|400) ;; *) echo "More people than root can read $f. Look at rule 5.1."; exit 1 ;; esac
pid=$(cat /run/station/ssh.pid 2>/dev/null)
kill -0 "$pid" 2>/dev/null || { echo "SSH is not running. Start it: station restart ssh"; exit 1; }
for _ in 1 2 3 4 5 6; do echo | nc -w 2 127.0.0.1 22 | grep -q ^SSH && up=1 && break; sleep 0.5; done
[ -n "$up" ] || { echo "SSH does not answer. Look with: station list"; exit 1; }
[ $(($(date +%s) - $(ps -o etimes= -p "$pid"))) -ge $(($(stat -c %Y $f) - 1)) ] || { echo "The file is right, but the SSH that is running is still the old one. What makes it read its settings?"; exit 1; }
echo "The three rules of today are in their place, and the copies of tonight will still work."
