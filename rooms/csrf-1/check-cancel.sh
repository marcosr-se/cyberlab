# The link of the email: to open it does nothing, and the button does it
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
curl -s -m 5 -o /dev/null -c "$D/leo" -d "user=leo" -d "password=leo-9Tq" $U/login
list() { curl -s -m 5 -b "$D/leo" $U/account | grep '<li>'; }
id=$(list | grep -v cancelled | head -1 | sed 's/[^0-9]*\([0-9]*\).*/\1/')
[ -n "$id" ] || { [ -n "$(list)" ] && echo "All the orders of Leo are cancelled already. Type restart-site, and check again." || echo "Leo cannot log in, or does not see his orders."; exit 1; }
link=$(grep "order=$id&" /var/log/site/emails.log | sed 's/.*http:\/\/localhost//')
page=$(curl -s -m 5 -w '\n%{http_code}' "$U$link")
list | grep "Order $id" | grep -q cancelled && { echo "A program that only looks at the links of the emails opens the one of the order $id, and the order is cancelled."; exit 1; }
[ "$(echo "$page" | tail -1)" = 200 ] || { echo "Leo opens the link of his email, and the shop answers $(echo "$page" | tail -1). He should see a page with a button."; exit 1; }
echo "$page" | grep -i '<form' | grep -i 'method="post"' | grep -q '/cancel' || { echo "Leo opens the link of his email, and there is no form that sends a POST to /cancel."; exit 1; }
[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -d "order=$id" -d "key=0000" $U/cancel)" = 404 ] || { echo "Somebody presses the button with a wrong key. The answer has to be 404."; exit 1; }
fields=(); while IFS= read -r f; do n=$(echo "$f" | sed 's/.*name="\([^"]*\)".*/\1/'); v=$(echo "$f" | sed 's/.*value="\([^"]*\)".*/\1/'); fields+=(--data-urlencode "$n=$v"); done < <(echo "$page" | grep -o '<input[^>]*>')
[ ${#fields[@]} -gt 0 ] || { echo "The form of the button does not bring the order and its key, so the shop will not know which one it is."; exit 1; }
code=$(curl -s -m 5 -o /dev/null -w '%{http_code}' "${fields[@]}" $U/cancel)
list | grep "Order $id" | grep -q cancelled || { echo "Leo opens the link and presses the button, the shop answers $code, and the order is not cancelled."; exit 1; }
echo "To look at it does nothing. To press the button does."
