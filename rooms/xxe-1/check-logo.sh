# The logos: also the ones of the drawing programs, which bring a DOCTYPE without any bad intention
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; mark=mark$RANDOM$RANDOM; echo "$mark" > "$D/secret"; chmod 755 "$D"; chmod 644 "$D/secret"
send() { curl -s -m 5 -w '\n%{http_code}' -F "logo=@$1" $U/logo; }
printf '<svg xmlns="http://www.w3.org/2000/svg"><title>Karl &amp; Co</title></svg>' > "$D/good.svg"
send "$D/good.svg" | grep -q 'Karl &amp; Co' || { echo "Karl & Co sends a logo without anything strange, and the shop does not read its title."; exit 1; }
printf '<?xml version="1.0"?>\n<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">\n<svg xmlns="http://www.w3.org/2000/svg"><title>Rope and Sons</title></svg>' > "$D/rope.svg"
send "$D/rope.svg" | grep -q 'Rope and Sons' || { echo "The logo of Rope and Sons was made with a drawing program, which always writes a DOCTYPE. It is honest, and now the shop does not accept it."; exit 1; }
make() { printf '<?xml version="1.0"%s?>\n<!DOCTYPE svg [ <!ENTITY c SYSTEM "file://%s"> ]>\n<svg><title>&c;</title></svg>' "$1" "$2"; }
make "" "$D/secret" > "$D/a.svg"; send "$D/a.svg" | grep -q "$mark" && { echo "A logo asks for a file of this machine, and the shop writes it as its title."; exit 1; }
{ printf '\376\377'; make ' encoding="UTF-16BE"' "$D/secret" | iconv -f UTF-8 -t UTF-16BE; } > "$D/b.svg"; send "$D/b.svg" | grep -q "$mark" && { echo "The same logo, written with another kind of letters (UTF-16), opens a file of this machine."; exit 1; }
make "" "$D/nothing" > "$D/c.svg"; one=$(send "$D/a.svg" | tail -1); two=$(send "$D/c.svg" | tail -1)
[ "$one" = "$two" ] || { echo "The page does not show the file any more. But the reader still opens it: the answer is $one if the file exists, and $two if it does not."; exit 1; }
[ "$one" != 500 ] || { echo "A strange logo makes the page fail."; exit 1; }
echo "A logo is only a drawing."
