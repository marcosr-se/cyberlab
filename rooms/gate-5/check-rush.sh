# Two that are only seen on a bad day: many at the same time, and a page that fails
U=http://localhost; S=/srv/site; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; left=0
no() { echo "$*"; exit 1; }
for u in leo:leo-9Tq mia:mia123; do n=${u%%:*}; curl -s -m 5 -i -d user=$n -d "password=${u#*:}" $U/login | tr -d '\r' | sed -n 's/^[Ss]et-[Cc]ookie: card=\([^;]*\).*/\1/p' > "$D/$n"; done
money() { curl -s -m 5 -b "card=$(cat "$D/$1")" $U/account | grep -oE '<b>[0-9]+ euros' | grep -oE '[0-9]+'; }
use() { curl -s -m 20 -o /dev/null -b "card=$(cat "$D/$1")" -d "code=$2" $U/coupon; }
next() { local n; n=$(cat /lab/next 2>/dev/null || echo 2); echo $((n < 890 ? n + 1 : 2)) > /lab/next; code=$(sed -n "${n}p" $S/coupons.csv); }
[ -n "$(money leo)" ] || no "Leo does not see the money of his account any more."
next; a=$(money leo); use leo "$code"; [ $(($(money leo) - a)) = 10 ] || no "Leo uses a new coupon, and he receives $(($(money leo) - a)) euros."
use leo "$code"; [ $(($(money leo) - a)) = 10 ] || no "The same coupon works again one second later."
next; one=$code; next; a=$(($(money leo) + $(money mia))); use leo "$one" & use mia "$code" & wait
[ $(($(money leo) + $(money mia) - a)) = 20 ] || no "Leo and Mia use two different coupons at the same time, and only one of the two receives the money."
bad=0; for _ in 1 2; do next; a=$(($(money leo) + $(money mia))); for i in 1 2 3 4 5; do use leo "$code" & use mia "$code" & done; wait; g=$((($(money leo) + $(money mia) - a) / 10)); [ $g -ge 1 ] || no "Ten people use the same coupon at the same time, and nobody receives the money. One of them has to."; [ $g -gt 1 ] && bad=1; done; left=$((left + bad))
L=/var/log/site/error.log; lines() { grep -vc 'Fatal Error' $L; }; size=$(lines)     # the reader of XML writes that line by itself
bad=0; printf '<parts><part>' > "$D/broken.xml"
{ curl -s -m 5 -b "card=$(cat "$D/leo")" "$U/repair?number=abc"; curl -s -m 5 -F "list=@$D/broken.xml" $U/parts; curl -s -m 5 -G --data-urlencode "from=http://a b" $U/photo; curl -s -m 5 -G --data-urlencode "from=http://nobody.example/" $U/photo; } > "$D/pages"
grep -q 'Exception\|at App\|\.java:\|/srv/site' "$D/pages" && bad=1; left=$((left + bad))
[ "$(lines)" -gt "$size" ] || grep -q 'System\.err\|printStackTrace()' $S/App.java || no "Now, when a page fails, the workshop does not know why. The visitor must not see it, and the people who repair it need it."
[ $left = 0 ] || no "Something still goes wrong on a bad day. Ways left: $left, of the two that there were."
echo "Many at once, or a page that fails: nobody wins anything."
