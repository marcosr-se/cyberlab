cd ~/company
a=$(exiftool -Author website/prices.pdf | sed 's/.*: //')
p=$(grep ', Prices<' website/team.html | sed 's/.*<li>//; s/,.*//' | tr A-Z a-z); d=$(grep ', Director<' website/team.html | sed 's/.*<li>//; s/,.*//' | tr A-Z a-z)
make() { f=${1% *}; l=${1#* }; case $2 in 1) echo "$(echo $f | cut -c1).$l" ;; 2) echo "$f.$(echo $l | cut -c1)" ;; 3) echo "$l$(echo $f | cut -c1)" ;; 4) echo "${f}_$(echo $l | cut -c1-3)" ;; esac; }
for k in 1 2 3 4; do [ "$(make "$p" $k)" = "$a" ] && echo "boss=$(make "$d" $k)"; done
cd website; for f in *.jpg; do g=$(exiftool -GPSPosition "$f"); case $g in "" | *"44 deg 12'"*) ;; *) echo "home=$f" ;; esac; done; cd ..
for n in $(cut -d' ' -f2 certificates.txt | sort -u); do grep -q "$n" inventory.txt || echo "unknown=$n"; done
echo "names=c"
