open() { timeout 2 bash -c "</dev/tcp/target/$1" 2>/dev/null; }
# normal use first
for p in 22 80 5000; do open $p || { echo "Port $p has stopped working, and people need it."; exit 1; }; done
[ "$(printf 'HELLO\n' | timeout 5 nc -N target 5000 | grep -c FLAG)" = 1 ] || { echo "The weather service does not answer as before."; exit 1; }
nmap -Pn -n -p 3000,7000,8080,8888,9000 target | grep -q open || { echo "The sensors have stopped working."; exit 1; }
# then the attack, twice: a service that was only stopped comes back
for try in 1 2; do
  found=$(nmap -Pn -n -T4 -p 40000-42000 target | grep open)
  [ -n "$found" ] && { echo "The hidden service is still there: $found"; exit 1; }
  [ $try = 1 ] && sleep 5
done
echo "The hidden service is gone, and the others still work."
