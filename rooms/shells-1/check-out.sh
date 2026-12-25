# The calls that go out: Lisbon, in its three ports, and nobody else. Both in the file and in the wall that is working now
out=$(nft -c -f /etc/nftables.conf 2>&1) || { echo "The firewall does not accept the file:"; echo "$out" | head -6; exit 1; }
try() { timeout 2 bash -c "</dev/tcp/$1/$2" 2>/dev/null; }
now() {
  for p in 8080 5514 22; do try 10.13.37.20 $p || { echo "$1, the branch cannot call Lisbon at port $p, and README.txt says that it has to."; exit 1; }; done
  try 10.13.37.66 80 && { echo "$1, this machine can still call 10.13.37.66, which is not in README.txt."; exit 1; }
  try 10.13.37.20 9999 && { echo "$1, this machine can call Lisbon at any port. Open only the three of README.txt."; exit 1; }
  curl -s -m 4 http://localhost/ | grep -q "boxes for you" || { echo "$1, the workshop does not know how many boxes there are in Lisbon."; exit 1; }
}
now "With the wall that is working now"
nft -f /etc/nftables.conf; now "With the wall of the file"
nft list chain inet wall input | grep -q "policy drop" || { echo "The chain for what comes in has changed. It was right: leave it with its policy drop."; exit 1; }
echo "This machine only calls Lisbon, at three ports."
