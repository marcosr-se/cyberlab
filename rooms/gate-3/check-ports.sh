# From the attack box: which doors answer?
curl -s -m 5 http://target/ | grep -q "today: [0-9]" || { echo "The website does not say how many pieces have been ordered today. It needs the memory, at 127.0.0.1 port 6379."; exit 1; }
n=0; for p in 21 23 25 111 139 445 3000 5432 6379 7000 8080 8081 8888 9000; do timeout 2 bash -c "</dev/tcp/target/$p" 2>/dev/null && n=$((n + 1)); done
timeout 2 bash -c "</dev/tcp/target/22" 2>/dev/null || { echo "SSH does not answer. Look at its settings with: sshd -t"; exit 1; }
[ $n = 0 ] || { echo "From outside, besides 22 and 80, there are still doors that answer. How many: $n."; exit 1; }
echo "From outside, only 22 and 80 answer."
