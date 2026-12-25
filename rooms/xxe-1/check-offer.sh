# The offers: the honest ones go on, and a file of the visitor does not open files of the shop
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; mark=mark$RANDOM$RANDOM; echo "$mark" > "$D/secret"; chmod 755 "$D"; chmod 644 "$D/secret"
send() { curl -s -m 5 -w '\n%{http_code}' -F "offer=@$1" $U/offer; }
printf '<?xml version="1.0"?>\n<offer><from>Karl &amp; Co</from><what>12 screws &lt; 3 cm</what><conditions>We pay the transport.</conditions></offer>' > "$D/good.xml"
r=$(send "$D/good.xml"); echo "$r" | grep -q 'Karl &amp; Co' && echo "$r" | grep -q '12 screws &lt; 3 cm' || { echo "Karl & Co sends an offer without anything strange, and the shop does not read it."; exit 1; }
make() { printf '<?xml version="1.0"%s?>\n<!DOCTYPE offer [ <!ENTITY c SYSTEM "file://%s"> ]>\n<offer><from>x</from><what>y</what><conditions>&c;</conditions></offer>' "$1" "$2"; }
make "" "$D/secret" > "$D/a.xml"; send "$D/a.xml" | grep -q "$mark" && { echo "An offer asks for a file of this machine, and the shop writes it in the page. It is what happened with Anna."; exit 1; }
{ printf '\376\377'; make ' encoding="UTF-16BE"' "$D/secret" | iconv -f UTF-8 -t UTF-16BE; } > "$D/b.xml"; send "$D/b.xml" | grep -q "$mark" && { echo "The same offer, written with another kind of letters (UTF-16), opens a file of this machine. If you look for a word in the text, you do not see it. Tell the reader, and not the text."; exit 1; }
make "" "$D/nothing" > "$D/c.xml"; one=$(send "$D/a.xml" | tail -1); two=$(send "$D/c.xml" | tail -1)
[ "$one" = "$two" ] || { echo "The page does not show the file any more. But the reader still opens it: if the file exists the answer is $one, and if it does not exist it is $two. So a stranger can ask which files you have."; exit 1; }
echo '<!ELEMENT offer ANY>' > "$D/there.dtd"; chmod 644 "$D/there.dtd"; doc() { printf '<?xml version="1.0"?>\n<!DOCTYPE offer SYSTEM "file://%s">\n<offer><from>x</from><what>y</what></offer>' "$1"; }
doc "$D/there.dtd" > "$D/d.xml"; doc "$D/nothing.dtd" > "$D/e.xml"; three=$(send "$D/d.xml" | tail -1); four=$(send "$D/e.xml" | tail -1)
[ "$three" = "$four" ] || { echo "The conditions do not open files any more. But the first line of an offer, the DOCTYPE, can name a file too, and the reader still goes for it ($three if it exists, $four if it does not). There is a switch that does not let any DOCTYPE in."; exit 1; }
[ "$one" != 500 ] || { echo "An offer with a DOCTYPE makes the page fail."; exit 1; }
echo "An offer is only an offer."
