# From the attack box, as its user. First the work of every day, then what anybody outside can try.
O="-n -o BatchMode=yes -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"
page=$(curl -s -m 6 http://target/)
[ -n "$page" ] || { echo "The website does not answer from outside. It is the only thing that has to be open to everybody."; exit 1; }
grep -q "Lamps left" <<< "$page" || { echo "The website is on, but it cannot ask the stock how many lamps are left. The stock has to be on, at 127.0.0.1 port 5432."; exit 1; }
keys=0
for k in ~/.ssh/id_*; do
  case $k in *.pub|*'*') continue ;; esac
  keys=$((keys + 1))
  ssh-keygen -y -P '' -f "$k" >/dev/null 2>&1 || { echo "The private key has a passphrase. It is a very good habit, but this button cannot type it. In this lab, make the pair again without one."; exit 1; }
done
[ $keys -gt 0 ] || { echo "There is no pair of keys in the attack box yet. Make it there with ssh-keygen, and accept the place that it proposes."; exit 1; }
why=$(ssh $O ada@target true 2>&1) || {
  case $why in
    *refused*|*"timed out"*) echo "SSH does not answer at port 22. Look at its settings with «sshd -t»: if there is a mistake, it cannot start." ;;
    *) echo "Ada cannot log in with her key: nobody can work now. Is her public key in /home/ada/.ssh/authorized_keys?" ;;
  esac; exit 1; }
open=$(timeout 100 nmap -p- -T4 -oG - target | grep -oE '[0-9]+/open/' | cut -d/ -f1 | grep -vxE '22|80' | tr '\n' ' ')
[ -z "$open" ] || { echo "Ada gets in with her key. But from outside there are more doors than 22 and 80: ${open% }"; exit 1; }
how=$(ssh $O -o PreferredAuthentications=none ada@target true 2>&1)
grep -qE 'password|keyboard' <<< "$how" && { echo "Ada gets in with her key, but SSH still accepts passwords. If you have already changed the file, has SSH started again since then?"; exit 1; }
exit 0
