# The new files: a text that anybody can read, without anything that the shop already knows
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
make() { java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Make "$@"; }
open() { curl -s -m 5 -w '\n%{http_code}' -F "file=@$1" $U/open; }
[ "$(curl -s -m 5 -o "$D/new" -w '%{http_code}' -d what=lamp -d number=4 $U/save)" = 200 ] || { echo "Mia wants to keep an order of four lamps in a file, and the shop does not give her any."; exit 1; }
[ "$(head -c 2 "$D/new" | od -An -tx1 | tr -d ' \n')" != aced ] || { echo "The new files are still objects of Java: they begin with ac ed."; exit 1; }
grep -aq '^lamp;4' "$D/new" && [ "$(tr -d '[:print:]\r\n' < "$D/new" | wc -c | tr -d ' ')" = 0 ] || { echo "The file of an order of four lamps has to be a text like this one: lamp;4"; exit 1; }
grep -aq 'lamp;4;' "$D/new" && { echo "In the file there is something after the number. If it is the price, the shop knows it already, and a visitor could change it."; exit 1; }
open "$D/new" | grep -q '4 x lamp: <b>140 euros' || { echo "Mia opens the file that she has just kept, and she does not see her four lamps, 140 euros."; exit 1; }
printf 'compass;2\r\n' > "$D/win"; open "$D/win" | grep -q '2 x compass: <b>40 euros' || { echo "Omar has opened his file with the Notepad of Windows, which ends the lines in another way, and the shop does not read it any more. strip() helps."; exit 1; }
for t in 'lamp;-3' 'lamp;0' 'lamp;9999' 'lamp;many' 'boat;1' 'lamp' ';' 'lamp;99999999999'; do printf '%s' "$t" > "$D/odd"; r=$(open "$D/odd" | tail -1); [ "$r" = 400 ] || { echo "Somebody writes «${t}» in their file, and the shop answers $r. When it comes back, you have to look at it as if it were the first time."; exit 1; }; done
make order lamp 2 1 > "$D/cheap"; r=$(open "$D/cheap"); echo "$r" | grep -q '2 x lamp: <b>70 euros' || [ "$(echo "$r" | tail -1)" = 400 ] || { echo "An old file says that a lamp costs one euro, and the shop believes it. The price is in the shop."; exit 1; }
make order lamp -5 35 > "$D/minus"; [ "$(open "$D/minus" | tail -1)" = 400 ] || { echo "An old file asks for -5 lamps, and the shop gives money back. The number has to be looked at there too."; exit 1; }
echo "A file is only a text, and the shop looks at it again when it comes back."
