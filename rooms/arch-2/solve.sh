cd ~/net
for c in camera-1 camera-2 camera-3 camera-4 camera-5 camera-6; do sees $c | grep -q ' salaries ' && echo "wrong=$c"; done
p=$(grep 'meeting-room' ports.csv | cut -d, -f2); m=$(grep '^printer,' devices.csv | cut -d, -f4)
l=$(grep "client sw-2 port $p " radius.log | grep "Login OK: .$m"); d=$(cut -c1-10 <<< "$l"); h=$(cut -c12-13 <<< "$l")
echo "who=$(grep "^$d,$h:" bookings.csv | cut -d, -f4)"
i=$(grep '^printer,' devices.csv | cut -d, -f3); a=$(grep " $i " flows.txt | grep ' 443$' | sort -nr | head -1 | cut -d' ' -f4); echo "flow=$(grep ",$a," devices.csv | cut -d, -f1)"
echo "passed=$(grep '%' waf.log | grep ' 200$' | cut -d' ' -f2 | sort -u)"
for f in nights/*; do [ "$(grep -c ' 503 ' $f)" -gt 100 ] && { n=${f#nights/}; echo "night=${n%.log}"; echo "page=$(grep ' 503 ' $f | cut -d' ' -f3 | cut -d'?' -f1 | sort -u)"; }; done
echo "dns=BACC"
echo "arrive=CADBC"
echo "filter=DBAFC"
echo "roads=CBDAFE"
echo "fail=COOCU"
