cd /home/student/doors || exit 1
for f in cards.csv locks.csv; do [ -s "$f" ] || { echo "$f is missing or empty. Press Reset, and begin again."; exit 1; }; done
state() { grep "^$1," cards.csv | cut -d, -f4 | tr -d ' \r'; }
while IFS=, read -r c p doors s; do
  [ "$c" = card ] || [ -z "$c" ] && continue
  case "$(printf %s "$s" | tr -d ' \r')" in on|off) ;; *) echo "The last column of $c has to be on or off."; exit 1;; esac
done < cards.csv
for c in $(cut -d' ' -f4 badge.log | grep card- | sort -u) $(cut -d, -f5 visitors.csv | grep visitor-); do
  [ "$(grep -c "^$c," cards.csv)" = 1 ] || { echo "$c has to be in cards.csv, once. A card is switched off, and not deleted: the records still speak of it."; exit 1; }
done
# who left
for p in $(grep -E ',[0-9]{4}-' people.csv | cut -d, -f1); do grep "^[^,]*,$p," cards.csv | grep -q ',on' && { echo "$p left the company, and one of their cards still opens."; exit 1; }; done
# the lost card
c=$(grep -o 'has lost card-[0-9]*' desk.txt | cut -d' ' -f3); lost=$c
[ "$(state "$c")" = off ] || { echo "In desk.txt there is a card that somebody lost, and it still opens."; exit 1; }
# the same number in two buildings, in less than a quarter of an hour
two=$(awk '$6 == "yes" && $4 != "button" { split($2, h, ":"); m = h[1] * 60 + h[2]; if ($3 == "workshop-door") { k = $1 $4; if (k in at && m - at[k] < 15) print $4 } else at[$1 $4] = m }' badge.log | sort -u)
[ "$(state "$two")" = off ] || { echo "There are two cards with the same number, and that number still opens."; exit 1; }
# the visitor who never left
for c in $(cut -d, -f5 visitors.csv | grep visitor-); do
  if grep -q " $c visitor returned" badge.log; then [ "$(state "$c")" = on ] || { echo "$c came back to its box. The next visitor needs it."; exit 1; }
  else [ "$(state "$c")" = off ] || { echo "$c never came back, and it still opens the door."; exit 1; }; fi
done
# everybody else goes on working, with the doors of their role
while IFS=, read -r p role last; do
  [ "$p" = person ] || [ -n "$last" ] && continue
  want=$(grep "^$role," roles.csv | cut -d, -f2 | tr ' ' '\n' | sort)
  mine=$(grep "^[^,]*,$p," cards.csv | grep -v -e "^$two," -e "^$lost,")
  if [ -n "$mine" ]; then grep -q ',on' <<< "$mine" || { echo "$p works here, and cannot come in any more."; exit 1; }; fi
  while IFS=, read -r c _ doors s; do
    [ -z "$c" ] && continue; case "$s" in *off*) continue;; esac
    has=$(tr ' ' '\n' <<< "$doors" | grep . | sort)
    for d in $has; do grep -qx "$d" <<< "$want" || { echo "The card of $p opens $d, and the role is $role."; exit 1; }; done
    for d in $want; do grep -qx "$d" <<< "$has" || { echo "The card of $p does not open $d any more, and the role is $role."; exit 1; }; done
  done < <(grep "^[^,]*,$p," cards.csv)
done < people.csv
# the keys of metal
while IFS=, read -r k d p given back; do
  [ "$k" = key ] && continue
  if grep -q "^$p,.*,2" people.csv && [ -z "$back" ]; then grep -q "^$d,change" locks.csv || { echo "$k is in the pocket of somebody who left. A key cannot be switched off: what is changed?"; exit 1; }; bad="$bad $d"; fi
done < keys.csv
for d in $(tail -n +2 locks.csv | cut -d, -f1); do
  case "$bad " in *" $d "*) ;; *) grep -q "^$d,change" locks.csv && { echo "You change the lock of $d, and all its keys are where they should be. It costs money, and new keys for everybody."; exit 1; };; esac
done
[ "$(tail -n +2 locks.csv | grep -c .)" = 4 ] || { echo "locks.csv has to have its four doors."; exit 1; }
echo "Each card opens what its person needs, the lost ones are dead, and one lock is on its way."
