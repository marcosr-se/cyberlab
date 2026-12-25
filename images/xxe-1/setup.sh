#!/bin/bash
set -e
n() { shuf -i "$1" -n1; }
cd /srv/site
percent=$(n 11-29)
echo "Only for us: with this supplier we can go up to $percent percent more. Do not tell them." > terms.txt
echo "server=mail.lantern.example password=$(n 100000-999999)" > mail.conf
lab-answer percent "$percent"

# The files that the suppliers have sent
mkdir -p /root/files /srv/received
cat > /root/files/anna.xml <<'X'
<?xml version="1.0"?>
<!DOCTYPE offer [
  <!ENTITY terms SYSTEM "terms.txt">
]>
<offer>
  <from>Anna, of Rope and Sons</from>
  <what>40 metres of rope</what>
  <conditions>&terms;</conditions>
</offer>
X
printf '<?xml version="1.0"?>\n<offer>\n  <from>Karl &amp; Co</from>\n  <what>12 brass screws</what>\n  <conditions>We pay the transport.</conditions>\n</offer>\n' > /root/files/karl.xml
cat > /root/files/rope.svg <<'X'
<?xml version="1.0"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
<svg xmlns="http://www.w3.org/2000/svg" width="60" height="60"><title>Rope and Sons</title><circle cx="30" cy="30" r="20"/></svg>
X
who=($(shuf -e ada iker omar nina ruth paul jon eva max sofia luis ines hugo carla dario noa alba bruno teo vera olga marc lola ivan))
things=("20 lamps" "a box of screws" "ten barometers" "paint for boats" "3 anchors" "two hundred nails"); i=0
for w in "${who[@]}"; do
  what=${things[$((RANDOM % 6))]}; f=/srv/received/$w.xml; name=$(echo "${w:0:1}" | tr a-z A-Z)${w:1}
  case $i in
    0) secret=$(shuf -n1 -e /srv/site/mail.conf /etc/passwd /srv/site/App.java)
       printf '<?xml version="1.0" encoding="UTF-16BE"?>\n<!DOCTYPE offer [ <!ENTITY c SYSTEM "file://%s"> ]>\n<offer>\n  <from>%s</from>\n  <what>%s</what>\n  <conditions>&c;</conditions>\n</offer>\n' "$secret" "$name" "$what" | iconv -f UTF-8 -t UTF-16BE > /tmp/odd
       { printf '\376\377'; cat /tmp/odd; } > "$f"; rm /tmp/odd; lab-answer supplier "$w"; lab-answer secret "$(basename "$secret")" ;;
    1 | 2) printf '<?xml version="1.0"?>\n<!DOCTYPE offer [ <!ENTITY me "%s and Family"> ]>\n<offer>\n  <from>&me;</from>\n  <what>%s</what>\n  <conditions>&me; pays the transport.</conditions>\n</offer>\n' "$name" "$what" > "$f" ;;
    3) sed "s/Anna, of Rope and Sons/$name, of Rope and Sons/; s/40 metres of rope/$what/" /root/files/anna.xml > "$f" ;;
    *) printf '<?xml version="1.0"?>\n<offer>\n  <from>%s</from>\n  <what>%s</what>\n  <conditions>%s</conditions>\n</offer>\n' "$name" "$what" "$(shuf -n1 -e 'We pay the transport.' 'In May.' '30 days.')" > "$f" ;;
  esac
  i=$((i + 1))
done
