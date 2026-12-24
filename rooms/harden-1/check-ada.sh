# From the attack box: Ada does her work of every day.
O="-n -o BatchMode=yes -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"
ssh $O ada@target true 2>/dev/null || { echo "Ada cannot log in with her key. Repair the doors first."; exit 1; }
ssh $O ada@target 'sudo -n station restart website || echo tide-4481 | sudo -S -p "" station restart website' 2>/dev/null | grep -q "website: restarted" \
  || { echo "Ada logs in, but «sudo station restart website» does not work for her. It is her job. Look at her rule, and let «visudo -c» look for mistakes."; exit 1; }
for _ in 1 2 3 4 5 6 7 8; do curl -s -m 4 http://target/ | grep -q "Lamps left" && exit 0; sleep 1; done
echo "Ada restarts the website, but it does not come back."; exit 1
