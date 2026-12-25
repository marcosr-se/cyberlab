export NET=/home/student/net
[ "$(grep -v '^#' $NET/theirs.conf | grep -c '3des')" = 2 ] || { echo "You have changed theirs.conf. That file belongs to the workshop: only ours.conf is yours. Press Reset to have it back."; exit 1; }
o=$(tunnel 2>&1); c=$?
if [ $c != 0 ]; then
  [ $c = 2 ] && echo "The tunnel goes up, but we offer something old. What we offer is what an attacker in the middle will ask for." || grep -v '^$' <<< "$o" | tail -4
  exit 1
fi
grep -q 'aes128' $NET/ours.conf && { echo "It works, but we still offer aes128-sha1 or something like it. Leave only what the two agreed."; exit 1; }
echo "The two phases agree, with nothing old in our list, and the tunnel is up."
