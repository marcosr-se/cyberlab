# The gift card: the one of Ruth, and no other
U=http://localhost
use() { curl -s -m 9 -w '\n%{http_code}' -G --data-urlencode "code=$1" $U/gift; }
use QNKCDZO | grep -q "50 euros" || { echo "Ruth uses her card, QNKCDZO, and she does not have her 50 euros. If the page is empty, look at the end of /var/log/site/error.log."; exit 1; }
for c in 240610708 314282422 aabg7XSs s878926199a 0e830400451993494058024219903391 0 "" qnkcdzo; do
  r=$(use "$c"); echo "$r" | grep -q "50 euros" && { echo "Somebody writes the card «${c}», which is not the one of Ruth, and has her 50 euros."; exit 1; }
  [ "$(echo "$r" | tail -1)" != 500 ] || { echo "Somebody writes the card «${c}», and the page fails."; exit 1; }
done
echo "Only the card of Ruth is the card of Ruth."
