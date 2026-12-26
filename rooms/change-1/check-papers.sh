cd /home/student/change || exit 1
no() { echo "$1"; exit 1; }
addr() { grep "^$1," machines.csv | cut -d, -f2; }
old=$(addr orders-db); new=$(addr orders-db-new); a=${old##*.}; b=${new##*.}
cd papers || exit 1
for x in drawing procedure-copies procedure-restart emergency-card policy-orders ticket-097; do [ -s $x.txt ] || no "papers/$x.txt is missing or empty."; done
grep -qwF "$old" ticket-097.txt && ! grep -qwF "$new" ticket-097.txt && grep -q 'version 1,' ticket-097.txt || no "You have changed ticket-097.txt. It says what was true in 2025. History is not corrected."
grep -q 'version 2,' policy-orders.txt && ! grep -qF 10.13.20 policy-orders.txt || no "The policy does not say on which machine the orders live. It is still true, so it does not change."
ver() { sed -n 's/^version *\([0-9]*\).*/\1/p' "$1" | head -1; }
for x in procedure-copies:4 procedure-restart:3 emergency-card:5; do n=${x#*:}; p=${x%:*}.txt
  grep -qwF "$old" "$p" && no "papers/$p still sends people to the old machine."
  if grep -qwF "$new" "$p"; then [ "$(ver "$p")" -gt "$n" ] 2>/dev/null || no "You have changed papers/$p, and it still says version $n. Two different papers cannot have the same number."; fi
done
line=$(grep 'orders-db' drawing.txt)
grep -qE "(^|[^0-9])\.$a([^0-9]|$)" drawing.txt || grep -qwF "$old" drawing.txt && no "In papers/drawing.txt the orders are still in the old place."
grep -qE "\.$b([^0-9]|$)" <<< "$line" || no "In papers/drawing.txt, orders-db needs its new number."
for n in 11 70 75 80 21; do grep -qE "\.$n([^0-9]|$)" drawing.txt || no "Something else has disappeared from papers/drawing.txt: the .$n"; done
[ "$(ver drawing.txt)" -gt 7 ] 2>/dev/null || no "You have changed the drawing, and it still says version 7. Two different drawings cannot have the same number."
cd ..
f() { grep -i "^$1:" closing.txt | head -1 | cut -d: -f2- | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }
for x in "result" "shop closed at" "shop open again at" "real downtime" "what was different from the plan" "what is left to do"; do [ -n "$(f "$x")" ] || no "The papers are right. In closing.txt there is nothing after '$x:'."; done
c=$(grep 'IS CLOSED' morning.log | cut -d' ' -f1); o=$(grep 'IS OPEN' morning.log | cut -d' ' -f1); h() { grep -oE '[0-9]{1,2}:[0-9]{2}' <<< "$1" | head -1 | sed 's/^\([0-9]\):/0\1:/'; }
grep -qiE 'back|undone|fail' <<< "$(f result)" && no "Look at the end of morning.log. Did they go back?"
[ "$(h "$(f 'shop closed at')")" = "$c" ] && [ "$(h "$(f 'shop open again at')")" = "$o" ] || no "The two hours of the shop are in morning.log, and closing.txt has others."
real=$((10#${o%:*} * 60 + 10#${o#*:} - 10#${c%:*} * 60 - 10#${c#*:})); [ "$(f 'real downtime' | grep -oE '[0-9]+' | head -1)" = "$real" ] || no "The real downtime is the minutes between those two hours."
for x in "what was different from the plan" "what is left to do"; do [ "$(f "$x" | wc -w)" -ge 4 ] || no "Write a whole sentence after '$x:'. Somebody will read it in a year."; done
grep -qi label <<< "$(f 'what was different from the plan')" || no "One of the checks failed that morning. The closing has to say which one."
echo "The papers say what is true today, the old ticket says what was true then, and the change is closed."
