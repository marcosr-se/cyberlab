# What an owner writes, on the screen of the others
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
ask() { curl -s -m 5 -b "$D/c" -c "$D/c" "$@"; }
ask -o /dev/null -d user=leo -d password=leo-9Tq $U/login; mark=$RANDOM$RANDOM
token() { ask $U/board | grep -o 'type="hidden"[^>]*' | sed 's/.*value="\([^"]*\)".*/\1/'; }
say() { ask -o /dev/null --data-urlencode "token=$(token)" --data-urlencode "text=$1" $U/board; }
say "Fish & chips at 8 <3 $mark"; page=$(curl -s -m 5 $U/board)
echo "$page" | grep "$mark" | grep -q 'Fish &amp; chips at 8 &lt;3\|Fish & chips at 8 <3' || { echo "Leo writes «Fish & chips at 8 <3» on the board, and the others do not read exactly that."; exit 1; }
for t in "<script>go$mark()</script>" "<img src=x onerror=go$mark()>" "<b>hello$mark</b>" "<svg/onload=go$mark()>"; do
  say "$t"; curl -s -m 5 $U/board | grep "$mark" | grep -q '<script>go\|<img src=x\|<b>hello\|<svg/onload' && { echo "What Leo writes can be more than a text on the screen of the others."; exit 1; }
done
echo "On the board, a text is only a text."
