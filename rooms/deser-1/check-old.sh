# The files of before: the orders open, and nothing else is built from the bytes of a visitor
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; W=/srv/site/window.txt; H=/srv/site/hours.txt
make() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Make "$@"; }
open() { curl -s -m 5 -w '\n%{http_code}' -F "file=@$1" $U/open; }
make order compass 3 20 > "$D/good"; open "$D/good" | grep -q '3 x compass: <b>60 euros' || { echo "Leo has a file from last month, with three compasses, and the shop does not open it."; exit 1; }
before=$(cat $W); mark="mark$RANDOM$RANDOM"
make notice "$mark" > "$D/bad"; r=$(open "$D/bad" | tail -1); now=$(cat $W); printf '%s' "$before" > $W
[ "$now" = "$before" ] || { echo "Somebody opens a file with a Notice inside. The page says that it is not an order, and the window of the shop has changed. When you look at what it is, it is already built."; exit 1; }
before=$(cat $H); make hours "$mark" > "$D/other"; open "$D/other" > /dev/null; now=$(cat $H); printf '%s' "$before" > $H
[ "$now" = "$before" ] || { echo "The Notice does not come in any more. But somebody opens a file with Hours inside, and the opening hours of the shop have changed. Do not write the list of who may not come in: write who may."; exit 1; }
[ "$r" = 400 ] || { echo "Somebody opens a file with a Notice inside, and the shop answers $r. It should say 400."; exit 1; }
echo "hello" > "$D/text"; : > "$D/empty"; for f in text empty; do [ "$(open "$D/$f" | tail -1)" = 400 ] || { echo "Somebody opens a file that is not an order, and the shop does not answer 400."; exit 1; }; done
echo "From a file, only orders come out."
