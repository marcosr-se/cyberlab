# What is inside: a photo in PNG, of up to 2 MB, and nothing else
U=http://localhost; D=$(mktemp -d); G=/srv/site/uploads/reading-lamp.png
L=/srv/site/photos.csv
trap 'rest=$(grep -v "^Check " $L); echo "$rest" > $L; rm -rf "$D"' EXIT   # after the next restart, these photos are not on the wall any more
send() { curl -s -m 8 -o /dev/null -w '%{http_code}' -F "customer=$1" -F "photo=@$2;filename=holidays.png;type=image/png" $U/photo; }
count() { ls /srv/site/uploads | wc -l | tr -d ' '; }
{ cat $G; head -c 1500000 /dev/zero; } > "$D/big.png"; { cat $G; head -c 3000000 /dev/zero; } > "$D/huge.png"
for f in $G "$D/big.png"; do [ "$(send 'Check good' "$f")" = 302 ] || { echo "Somebody sends a good photo of $((($(wc -c < "$f") + 999) / 1000)) kB, and the shop does not accept it."; exit 1; }; done
echo '<h1>Hello</h1>' > "$D/page"; printf '\xff\xd8\xff\xe0\x00\x10JFIF' > "$D/jpeg"; printf '\x89PNG<h1>Hello</h1>' > "$D/almost"; printf 'PNG' > "$D/word"; : > "$D/empty"
before=$(count)
no() { code=$(send 'Check bad' "$D/$1"); case $code in 4*) ;; 500) echo "Somebody sends $2, and the page fails. It should be a calm 400."; exit 1;; *) echo "Somebody sends $2, with a name that ends in .png, and the shop accepts it."; exit 1;; esac; }
no page "a page of HTML"; no jpeg "a photo in JPEG"; no almost "a file that begins with only four of the eight bytes"; no word "a text of three letters"; no empty "an empty file"; no huge.png "a photo of 3 MB"
[ "$(count)" = "$before" ] || { echo "The shop says no to those files, but some of them are in the folder of the photos. Look first, and keep it after."; exit 1; }
echo "Only photos get in, and not too big."
