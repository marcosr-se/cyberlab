# From outside: first what people need, then all the doors, twice, because a service that was only stopped comes back
open() { timeout 2 bash -c "</dev/tcp/target/$1" 2>/dev/null; }
open 80 && curl -s -m 5 http://target/ | grep -q 'old shop' || { echo "The old shop does not answer any more, and there are customers who use it until June."; exit 1; }
open 22 || { echo "The technicians cannot come in: port 22 is closed."; exit 1; }
for try in 1 2; do
  for p in $(nmap -Pn -n -T4 -p- target </dev/null | grep ' open ' | cut -d/ -f1); do
    case $p in
      22 | 80) ;;
      5432) echo "Anybody can still talk to the data of the old shop, on port 5432. It has to listen only at 127.0.0.1."; exit 1 ;;
      *) echo "Port $p is still open, and it is not in the sheet."; exit 1 ;;
    esac
  done
  [ $try = 1 ] && sleep 4
done
echo "From outside there are two doors, and the two are in the sheet."
