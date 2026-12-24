open() { timeout 2 bash -c "</dev/tcp/target/$1" 2>/dev/null; }
curl -s -m 4 http://target/ | grep -q "Lantern Supplies" || { echo "From outside, the shop no longer answers on port 80. Customers come first."; exit 1; }
for p in 22 9000 5432; do open $p && { echo "From outside, port $p is still open."; exit 1; }; done; true
