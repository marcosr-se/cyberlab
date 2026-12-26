cd /home/student/doors
off() { sed "/^$1,/s/,on/,off/" cards.csv > .x; cat .x > cards.csv; }
for p in $(grep -E ',[0-9]{4}-' people.csv | cut -d, -f1); do off "$(grep ",$p," cards.csv | cut -d, -f1)"
  d=$(grep ",$p," keys.csv | grep ',$' | cut -d, -f2); [ -n "$d" ] && { sed "s/^$d,ok/$d,change/" locks.csv > .x; cat .x > locks.csv; }; done
off "$(grep -o 'has lost card-[0-9]*' desk.txt | cut -d' ' -f3)"
p=$(grep 'asks why' desk.txt | cut -d' ' -f3 | tr 'A-Z' 'a-z'); off "$(grep ",$p," cards.csv | cut -d, -f1)"
for c in $(cut -d, -f5 visitors.csv | grep visitor-); do grep -q "$c visitor returned" badge.log || off "$c"; done
for p in $(grep server-room cards.csv | cut -d, -f2); do grep -q "^$p,computers" people.csv || { sed "/,$p,/s/ server-room//" cards.csv > .x; cat .x > cards.csv; }; done
rm -f .x
