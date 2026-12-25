# The names: each photo has its own file, whatever the visitor calls it
export LC_ALL=C   # a photo is not a text
U=http://localhost; D=$(mktemp -d)
A=/srv/site/uploads/reading-lamp.png; B=/srv/site/uploads/my-barometer.png
L=/srv/site/photos.csv
tidy() { rest=$(grep -v '^Check ' $L); echo "$rest" > $L; }   # after the next restart, these photos are not on the wall any more
send() { curl -s -m 5 -o /dev/null -w '%{http_code}' -F "customer=$1" -F "photo=@$2;filename=$3" $U/photo; }
src() { curl -s -m 5 $U/ | grep "> $1</p>" | sed 's/.*src="//; s/".*//; s/&amp;/\&/g' | tail -1; }
for who in Mia Tom; do [ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$U$(src $who)")" = 200 ] || { echo "The photo of $who, which was already on the wall, does not come out any more."; exit 1; }; done
try() { # who, file, name
  code=$(send "$1" "$2" "$3")
  [ "$code" = 302 ] || { echo "Somebody sends a good photo, and its file is called «$3». The shop answers $code, and it should accept it."; exit 1; }
}
trap tidy EXIT
try "Check 1" $A twin.png; try "Check 2" $B twin.png
[ "$(src "Check 1")" != "$(src "Check 2")" ] || { echo "Two customers send two photos, and both files are called twin.png. On the wall, each one should have their own."; exit 1; }
try "Check 3" $A hello.html; try "Check 4" $B 'a b & c?.png'; try "Check 5" $A photo; try "Check 6" $B ../walker.png
for pair in 1:$A 2:$B 3:$A 4:$B 5:$A 6:$B; do
  who="Check ${pair%%:*}"; s=$(src "$who"); [ -n "$s" ] || { echo "Somebody has sent a photo, and it is not on the wall."; exit 1; }
  type=$(curl -s -m 5 -o "$D/got" -w '%{http_code}' "$U$s"; curl -s -i -m 5 "$U$s" | tr -d '\r' | grep -a -i '^content-type:' | cut -d' ' -f2)
  cmp -s "$D/got" "${pair#*:}" || { echo "Somebody sends a photo, and another thing comes out on the wall."; exit 1; }
  [ "$type" = 200image/png ] || { echo "Somebody sends a photo whose file is called hello.html, or has no ending, and the shop gives it back as «${type#200}». Everything on this wall should be image/png."; exit 1; }
  case "$s" in *twin*|*walker*|*hello*|*"a b"*|*a+b*|*%20b*) echo "The name that the visitor chose is still in the name of the file: $s"; exit 1;; esac
done
rm -rf "$D"; echo "Each photo has its own name, and the shop has chosen it."
