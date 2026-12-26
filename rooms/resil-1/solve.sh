cd ~/fire
for f in $(ls copies/*.tgz | sort -r); do tar tzf $f > /dev/null 2>&1 && [ "$(tar xzOf $f orders.csv 2>/dev/null | tail -1 | cut -d, -f1)" = END ] && break; done
g=$(basename $f .tgz); echo "good=$g"
d=$(grep -oE '2027-09-[0-9]+' fire.txt | cut -d- -f3); h=$(grep -oE '[0-9]+:00' fire.txt | cut -d: -f1); n=$(echo $g | cut -d- -f3)
echo "lost=$(( (10#$d - 10#$n) * 24 + 10#$h - 3 ))"
for s in orders mail website salaries designs; do
  grep "^$s," places.csv | grep -qE 'cloud|Porto' || echo "burnt=$s"
  grep "^$s," places.csv | grep -q ',no$' || echo "locked=$s"
done
l() { grep ",$1" systems.csv | cut -d, -f1; }
echo "order=$(l 'the network and')$(l 'the accounts of')$(l 'the database of the orders,the acc')$(l 'the shop')$(l 'the sales charts')"
echo "mirror=C"
echo "chain=52M"
echo "spare=DABGFCE"
echo "mean=3-1"
