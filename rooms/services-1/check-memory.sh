# Only the website talks with Redis, and the cards that anybody could read are worth nothing
for _ in 1 2 3 4 5 6 7 8; do curl -s -m 3 http://localhost/ | grep -q "Visits today" && break; sleep 0.5; done
curl -s -m 3 http://localhost/ | grep -q "Visits today" || { echo "The website does not work: it does not find its memory at 127.0.0.1. Look with: station list"; exit 1; }
ip=$(hostname -i | awk '{print $1}')
redis-cli -h "$ip" ping 2>/dev/null | grep -q PONG && { echo "Redis still answers from another machine. Is the line \"bind\" right, and did you restart it?"; exit 1; }
ss -Hltn | grep ':6379 ' | grep -qv '127.0.0.1:6379\|\[::1\]:6379' && { echo "Redis still waits at an address of the network."; exit 1; }
curl -s -m 3 -b "session=$(cat /run/lab/ada)" http://localhost/ | grep -q "Hello, ada" && { echo "The door is closed. But the card of Ada that you have read still opens her page."; exit 1; }
echo "Only this machine talks with Redis, the website works, and the old cards are worth nothing."
