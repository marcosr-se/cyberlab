curl -s -m 4 http://target/ | grep -q "Lantern Supplies" || { echo "The office cannot see the shop."; exit 1; }
curl -s -m 4 http://target:9000/ | grep -q "Stock panel" || { echo "The office cannot see the stock panel on port 9000."; exit 1; }
timeout 3 bash -c "</dev/tcp/target/22" 2>/dev/null || { echo "The office cannot log in through port 22."; exit 1; }
timeout 2 bash -c "</dev/tcp/target/5432" 2>/dev/null && { echo "The office can reach the database, and nobody should: only the machine itself."; exit 1; }; true
