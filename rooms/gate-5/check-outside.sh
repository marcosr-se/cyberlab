# What arrives from outside: an address, a list and a file. First the honest ones, and then the others.
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; left=0; chmod 755 "$D"
photo() { curl -s -m 5 -G -o "$D/photo" -w '%{http_code}' --data-urlencode "from=$1" $U/photo; }
[ "$(photo http://photos.example/lamp.png)" = 200 ] && [ "$(head -c 4 "$D/photo" | tail -c 3)" = PNG ] || { echo "A customer writes where the photo of the lamp is, and the workshop does not bring it."; exit 1; }
[ "$(photo http://short.example/k7)" = 200 ] && [ "$(head -c 4 "$D/photo" | tail -c 3)" = PNG ] || { echo "The photo of a customer is behind a short address, which jumps to the real one, and the workshop does not bring it any more."; exit 1; }
printf '<?xml version="1.0"?>\n<parts><part>glass &amp; brass</part><part>wick</part></parts>' > "$D/list.xml"
curl -s -m 5 -F "list=@$D/list.xml" $U/parts | grep -q 'glass &amp; brass' || { echo "A supplier sends an honest list of parts, and the workshop does not read it."; exit 1; }
curl -s -m 5 -o "$D/draft" --data-urlencode "what=ship lamp" --data-urlencode "problem=it does not turn on" $U/draft/keep
curl -s -m 5 -F "file=@$D/draft" $U/draft/open | grep -q 'ship lamp: it does not turn on' || { echo "A customer keeps a draft, opens it, and does not see their lamp."; exit 1; }
old() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Drafts "$@"; }
old draft compass "it points to the south" > "$D/old"; curl -s -m 5 -F "file=@$D/old" $U/draft/open | grep -q 'it points to the south' || { echo "A customer opens a draft of last month, and the workshop does not understand it."; exit 1; }
bad=0; for a in http://192.168.1.20/ http://short.example/z3 http://short.example/z4 http://127.1:9000/ http://my-lamps.example/ http://169.254.169.254/; do photo "$a" > /dev/null; grep -qa "Stock panel\|seen from inside\|only-for-this" "$D/photo" && bad=1; done; left=$((left + bad))
bad=0; mark=mark$RANDOM$RANDOM; echo "$mark" > "$D/secret"; chmod 644 "$D/secret"
x() { printf '<?xml version="1.0"%s?>\n<!DOCTYPE parts [ <!ENTITY c SYSTEM "file://%s"> ]>\n<parts><part>&c;</part></parts>' "$1" "$D/secret"; }
x "" > "$D/a.xml"; { printf '\376\377'; x ' encoding="UTF-16BE"' | iconv -f UTF-8 -t UTF-16BE; } > "$D/b.xml"
for f in a b; do curl -s -m 5 -F "list=@$D/$f.xml" $U/parts | grep -q "$mark" && bad=1; done; left=$((left + bad))
B=/srv/site/board.txt; before=$(cat $B); old board "$mark" > "$D/board"; curl -s -m 5 -F "file=@$D/board" $U/draft/open > /dev/null
[ "$(cat $B)" = "$before" ] || { left=$((left + 1)); printf '%s\n' "$before" > $B; }
[ $left = 0 ] || { echo "Something that arrives from outside still gives orders to the workshop. Ways left: $left, of the three that there were."; exit 1; }
echo "An address, a list and a file are only that."
