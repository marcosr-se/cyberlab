cd /home/student/change || exit 1
no() { echo "$1"; exit 1; }
list=$(sed 's/#.*//' order.txt | tr 'A-Z' 'a-z' | awk 'NF {print $1}'); [ -n "$list" ] || no "order.txt is empty. Write one service in each line."
seen=" "
for s in $list; do
  grep -q "^$s," services.csv || no "There is no service called $s in services.csv."
  [[ $seen == *" $s "* ]] && no "$s is twice."
  for n in $(grep "^$s," services.csv | cut -d, -f2); do [ "$n" = - ] && continue; [[ $seen == *" $n "* ]] || no "$s starts, asks for $n, and nobody answers."; done
  seen="$seen$s "
done
for s in $(tail -n +2 services.csv | cut -d, -f1); do
  case $s in door-cards|cameras) [[ $seen == *" $s "* ]] && no "$s does not need the orders, and nothing of this list needs it. Why do you cut it?";; *) [[ $seen == *" $s "* ]] || no "$s hangs from the orders, directly or through another one, and it is not in the list.";; esac
done
echo "Each one starts when the ones that it needs are already there."
