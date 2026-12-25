# The word "public" opens nothing, the program that watches goes on working, and no password is in sight
key=$(grep ^password= /etc/lantern/watch.key | cut -d= -f2-)
ask() { snmpget -v3 -l authPriv -u watch -a SHA -A "$key" -x AES -X "$key" -t 1 -r 1 localhost 1.3.6.1.2.1.1.6.0 2>&1; }
for _ in $(seq 10); do ask | grep -q cupboard && break; sleep 0.5; done
snmpget -v2c -c public -t 1 -r 1 localhost 1.3.6.1.2.1.1.6.0 2>/dev/null | grep -q cupboard && { echo "The machine still tells its state to whoever says \"public\". Did you restart it? station restart state"; exit 1; }
ask | grep -q cupboard || { echo "Now the program that watches cannot read the state either. The line has to be: rouser watch authpriv"; exit 1; }
ps -eo args= | grep '[s]tock-copy' | grep -q -- '--password ' && { echo "The password of the copies is still in the command line. Look at /etc/station/services/copies, and restart it."; exit 1; }
ps -eo args= | grep -q '[s]tock-copy --password-file /etc/lantern/stock.key' || { echo "The copies are not running. They need: stock-copy --password-file /etc/lantern/stock.key"; exit 1; }
[ "$(cat /etc/lantern/stock.key)" = "$(cat /run/lab/pass)" ] && { echo "Nothing is in sight any more. But the password that you have read is still the good one."; exit 1; }
[ -s /etc/lantern/stock.key ] || { echo "The file /etc/lantern/stock.key is empty."; exit 1; }
case $(stat -c %a /etc/lantern/stock.key) in *00) ;; *) echo "Anybody in this machine can read /etc/lantern/stock.key."; exit 1 ;; esac
echo "Only the program that watches reads the state, in secret, and no password is in sight."
