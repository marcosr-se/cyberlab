s=/home/student/fire/backup.sh; [ -s $s ] || { echo "I cannot find ~/fire/backup.sh."; exit 1; }
m=$(bash -n $s 2>&1) || { echo "Bash does not understand the program: $(head -1 <<< "$m" | sed 's/.*line/line/')"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; day=$(date +%F)
try() { # orders.csv for this try, or nothing
  rm -rf $T/fire; mkdir -p $T/fire/shop $T/fire/copies; : > $T/fire/copies/backup.log
  [ -n "$1" ] && printf "$1" > $T/fire/shop/orders.csv; echo "name,town" > $T/fire/shop/customers.csv; echo "name=Lantern" > $T/fire/shop/shop.conf
  (cd $T && HOME=$T bash $s) > $T/out 2>&1; code=$?
}
good='order,lamp,euros\n1,oval lamp,20\nEND,1 orders\n'
try "$good"; [ -s $T/fire/copies/$day.tgz ] || { echo "With everything in its place, it does not leave a copy in copies/$day.tgz."; head -2 $T/out; exit 1; }
[ $code = 0 ] || { echo "With everything in its place, it says that it has failed (exit code $code)."; head -2 $T/out; exit 1; }
[ "$(tar xzOf $T/fire/copies/$day.tgz orders.csv 2>/dev/null | tail -1)" = "END,1 orders" ] || { echo "The copy does not have the orders inside."; exit 1; }
grep -q OK $T/fire/copies/backup.log || { echo "With a good copy, it does not write OK in backup.log."; exit 1; }
for c in "" 'order,lamp,euros\n1,oval lamp,20\n2,des'; do
  try "$c"; w=$([ -n "$c" ] && echo "with the orders cut in the middle" || echo "without the file of the orders")
  grep -q OK $T/fire/copies/backup.log && { echo "I have tried it $w, and it still writes OK."; exit 1; }
  [ $code != 0 ] || { echo "I have tried it $w. It does not write OK, but it ends with exit code 0, as if all had gone well."; exit 1; }
done
echo "It says OK when the copy is good, and it fails out loud when it is not."
