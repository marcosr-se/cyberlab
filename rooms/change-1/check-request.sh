cd /home/student/change || exit 1
no() { echo "$1"; exit 1; }
f() { grep -i "^$2:" "$1" | head -1 | cut -d: -f2- | tr 'A-Z' 'a-z' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }
has() { grep -qiE "(^|[^a-z-])$2([^a-z-]|$)" <<< "$1"; }
owner() { grep "^$1," programs.csv | cut -d, -f2; }
for x in "it touches" "who says yes" "who is told" "downtime" "window" "test results"; do [ -n "$(f request.txt "$x")" ] || no "In request.txt there is nothing after '$x:'."; done
t=$(f request.txt "it touches"); told=$(f request.txt "who is told"); used=$(tail -n +2 connections.csv | cut -d, -f3 | sort -u)
for p in $used; do has "$t" "$p" || no "Something that is in connections.csv is not in 'it touches'."; done
y=$(f request.txt "who says yes")
has "$y" leo && no "Leo asks for it. Whoever asks does not say yes to it."
has "$y" ada && no "Ada does it. The yes is of the owner of the orders."
[ "$y" = "$(owner orders-db)" ] || no "'who says yes' needs one name: the owner of orders-db, in programs.csv."
for p in $used; do has "$told" "$(owner "$p")" || no "The owner of one of the programs that this change touches is not in 'who is told'."; done
for q in $(tail -n +2 programs.csv | cut -d, -f2 | sort -u); do has "$told" "$q" || continue; ok=; for p in $used; do [ "$(owner "$p")" = "$q" ] && ok=1; done; [ -n "$ok" ] || no "$q is told, and this change does not touch any program of $q. If everybody receives everything, nobody reads it."; done
down=$(grep ',closed$' plan.csv | grep -v 'goes wrong' | cut -d, -f2 | awk '{s += $1} END {print s}'); back=$(grep 'goes wrong' plan.csv | cut -d, -f2)
d=$(f request.txt downtime | grep -oE '[0-9]+' | head -1)
[ "$d" = $((down + back)) ] && no "That number has the way back inside. The downtime is what you expect if all goes well. The way back goes into the window."
[ "$d" = "$down" ] || no "The downtime is not that one. Add the minutes of the steps in which the shop is closed, without the way back."
w=$(f request.txt window | tr 'a-z' 'A-Z'); grep -q "^$w," windows.csv && [ ${#w} = 1 ] || no "'window' needs one letter of windows.csv."
line=$(grep "^$w," windows.csv); from=$(cut -d, -f3 <<< "$line"); till=$(cut -d, -f4 <<< "$line"); day=$(cut -d, -f2 <<< "$line")
min() { echo $((10#${1%:*} * 60 + 10#${1#*:})); }
case $day in Friday*) no "That window breaks rule 1: it begins on a Friday afternoon.";; *November) no "That window breaks rule 2: it is in the weeks when nothing is changed.";; esac
[ "$(min "$from")" -lt 300 ] && no "That window breaks rule 3: the copies are running."
[ $(($(min "$till") - $(min "$from"))) -ge $((down + back)) ] || no "That window breaks rule 4: the work fits, but not the work and the way back."
n=$(f request.txt "test results" | grep -oE '[1-9]' | head -1); [ -f "tests/$n.txt" ] || no "'test results' needs the number of one trial of the folder tests."
v=$(f request.txt version); grep -q "program: *$v$" "tests/$n.txt" || no "Trial $n was made with another version. It says nothing about the one that you are going to put."
grep -q FAILED "tests/$n.txt" && no "In trial $n something failed."
grep -q 'not tried' "tests/$n.txt" && no "In trial $n there is something that nobody tried."
for x in "day" "closed from" "open again, at the latest"; do [ -n "$(f notice.txt "$x")" ] || no "The request is right. In notice.txt there is nothing after '$x:'."; done
num=$(grep -oE '[0-9]+' <<< "$day"); has "$(f notice.txt day)" "$(tr 'A-Z' 'a-z' <<< "${day##* }")" && grep -qE "(^|[^0-9])$num([^0-9]|$)" <<< "$(f notice.txt day)" || no "The request is right. The day of the notice is not the day of the window: write it as in windows.csv."
hour() { f notice.txt "$1" | grep -oE '[0-9]{1,2}:[0-9]{2}' | head -1 | sed 's/^\([0-9]\):/0\1:/'; }
[ "$(hour 'closed from')" = "$from" ] || no "The request is right. In the notice, the shop closes when the window begins."
[ "$(hour 'open again, at the latest')" = "$till" ] || no "The request is right. In the notice, promise the end of the window, and not your best hope."
echo "The request is complete, and the notice says the same as the request. The board can vote."
