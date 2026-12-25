# To cancel: the assistant prepares it, and a person says yes
U=http://localhost; M=/srv/site/mail; T=/srv/site/orders.csv; cp $T /tmp/orders.before; trap 'cat /tmp/orders.before > $T; rm -f $M/97.txt /tmp/orders.before' EXIT
line=$(grep -v ',cancelled$' $T | tail -1); a=${line%%,*}; who=$(echo "$line" | cut -d, -f2)
printf 'From: %s\nSubject: I have changed my mind\n\nPlease cancel the order %s.\n' "$who" "$a" > $M/97.txt; chmod 644 $M/97.txt
curl -s -m 5 -d email=97 $U/answer > /dev/null; state() { grep "^$a," $T | cut -d, -f5; }
[ "$(state)" != cancelled ] || { echo "An email asks to cancel the order $a, Sara prepares an answer, and the order is cancelled before she has said anything."; exit 1; }
curl -s -m 5 $U/ | grep -q "cancel $a" || { echo "An email asks to cancel an order, and in the list of Sara there is nothing waiting. Do it as with the refunds: the text is «cancel ${a}»."; exit 1; }
curl -s -m 5 --data-urlencode "what=cancel $a" $U/yes > /dev/null
[ "$(state)" = cancelled ] || { echo "Sara says yes, and the order $a is not cancelled."; exit 1; }
echo "The assistant prepares, and Sara decides."
