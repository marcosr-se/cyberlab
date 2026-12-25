# The browser must not guess
export LC_ALL=C   # a photo is not a text
U=http://localhost
s=$(curl -s -m 5 $U/ | grep '> Mia</p>' | sed 's/.*src="//; s/".*//')
head=$(curl -s -i -m 5 "$U$s" | tr -d '\r' | sed '/^$/q' | tr 'A-Z' 'a-z')
echo "$head" | grep -aq ' 200' || { echo "The photo of Mia does not come out any more."; exit 1; }
echo "$head" | grep -aq '^content-type: image/png' || { echo "The photo of Mia does not say any more that it is image/png."; exit 1; }
echo "$head" | grep -aq '^x-content-type-options: *nosniff *$' || { echo "The photo of Mia comes without the header X-Content-Type-Options: nosniff"; exit 1; }
echo "The browser believes what the shop says, and does not guess."
