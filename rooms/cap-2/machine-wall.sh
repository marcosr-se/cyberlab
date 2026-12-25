# What files may call: what README.txt says, and nothing else. In the wall that is working, and in the file
[ -e /run/lab/later ] || { echo "The three weeks have not passed on this machine yet. In the tab root@target: three-weeks-later"; exit 1; }
read -r _ _ _ _ _ _ printers updates < /run/lab/case
out=$(nft -c -f /etc/nftables.conf 2>&1) || { echo "The firewall does not accept the file:"; echo "$out" | head -6; exit 1; }
# The doors of the other machines close for an instant after each visit, so each one is tried several times
open() { for _ in 1 2 3; do timeout 2 bash -c "</dev/tcp/$1/$2" 2>/dev/null && return 0; sleep 0.3; done; return 1; }
now() {
  for p in 22 5514; do open 10.13.37.30 $p || { echo "$1, files cannot call logs at port $p, and README.txt says that it has to."; exit 1; }; done
  open 10.13.37.20 80 && { echo "$1, files can still call an address that is not in README.txt."; exit 1; }
  open 10.13.37.30 9999 && { echo "$1, files can call logs at any port. Open only the two of README.txt."; exit 1; }
  for a in "$printers" "$updates"; do nft list chain inet wall output | grep -F -w -- "$a" | grep -q accept || { echo "$1, files cannot call $a, at port 443, and README.txt says that it has to."; exit 1; }; done
}
now "With the wall that is working now"
nft -f /etc/nftables.conf; now "With the wall of the file"
