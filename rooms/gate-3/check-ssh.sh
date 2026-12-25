# Ada comes in with her key, and nobody comes in in any other way
O="-n -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"; n=0
ssh $O -i /run/lab/ada -o IdentitiesOnly=yes ada@127.0.0.1 true 2>/dev/null || { echo "Ada cannot come in with her key any more, and she is the only one who looks after this machine."; exit 1; }
ssh $O -o PreferredAuthentications=none ada@127.0.0.1 true 2>&1 | grep -qE 'password|keyboard' && n=$((n + 1))
[ "$(sshd -T 2>/dev/null | sed -n 's/^permitrootlogin //p')" = no ] || n=$((n + 1))
[ $n = 0 ] || { echo "The doors are right, but in SSH there is still something to close. Things left: $n. If you have already changed the file, has SSH started again?"; exit 1; }
echo "Only 22 and 80 answer, and only Ada comes in, with her key."
