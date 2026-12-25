# The chat: it only begins in a page of the shop
U=http://localhost/chat
begin() { curl -s -m 3 -o /dev/null -w '%{http_code}' -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Version: 13" -H "Sec-WebSocket-Key: bGFudGVybiBzdXBwbGllcw==" "$@" $U; }
for o in https://lantern.example https://m.lantern.example; do
  code=$(begin -H "Origin: $o"); [ "$code" = 101 ] || { echo "Somebody opens the chat in $o, which is ours, and the answer is $code. It has to be 101."; exit 1; }
done
for o in https://free-lamps.example null https://magazine.example http://lantern.example https://lantern.example:8443 https://lantern.example.gifts.example https://prizes-lantern.example https://xm.lantern.example; do
  code=$(begin -H "Origin: $o"); [ "$code" = 101 ] && { echo "A page of $o opens the chat, with the session of its visitor, and the shop says 101."; exit 1; }
  [ "$code" = 403 ] || { echo "A page of $o wants to open the chat, and the answer is $code. It has to be 403."; exit 1; }
done
code=$(begin); [ "$code" = 403 ] || { echo "Somebody opens the chat without saying where they come from. A browser always says it. The answer is $code, and it has to be 403."; exit 1; }
echo "The conversation begins only at home."
