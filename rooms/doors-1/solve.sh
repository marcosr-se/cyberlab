cd ~/doors
cut -d' ' -f1,2,3 contact.log | sort -u > a.txt; grep ' yes' badge.log | cut -d' ' -f1,2,3 | sort -u > b.txt
echo "forced=$(diff b.txt a.txt | grep '>' | cut -d' ' -f3)"
grep 'people=2' camera.log | cut -d' ' -f1,2,3 | while read -r w; do [ "$(grep -c "^$w .* yes" badge.log)" = 1 ] && echo "tail=$(grep "^$w .* yes" badge.log | cut -d' ' -f5)"; done
for c in $(grep workshop-door badge.log | cut -d' ' -f4 | grep card- | sort -u); do
  grep "$c" badge.log | awk -v c="$c" '{ split($2, h, ":"); m = h[1] * 60 + h[2]; if ($3 == "workshop-door" && d == $1 && m - b < 15) print "copied=" c; if ($3 != "workshop-door") { d = $1; b = m } }' | sort -u; done
for c in $(cut -d, -f5 visitors.csv | grep visitor-); do grep -q "$c visitor returned" badge.log || echo "visitor=$(grep ",$c," visitors.csv | cut -d, -f2)"; done
rm a.txt b.txt
echo "sensors=BAFGCED"
echo "eyes=CEABD"
echo "radio=DAFBCE"
echo "wifi=3468"
