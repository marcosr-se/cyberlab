T=http://target; cd "$(mktemp -d)"
login() { curl -s -m 5 -o /dev/null -c "$1" -d "user=$1&password=$2" $T/login; }
get() { curl -s -m 5 -b "$1" "$T$2"; }
login mia mia123; login leo leo-9Tq; login omar omar-5Rf; login nobody x
# normal use first
seen=0
for u in mia leo omar; do
  ids=$(get $u /invoices | grep -o 'id=[0-9]*' | cut -d= -f2)
  for i in $ids; do
    get $u "/invoice?id=$i" | grep -q "<td>$u</td>" || { echo "$u cannot open their own invoice $i. The shop must keep working."; exit 1; }
    echo "$u $i" >> all; seen=$((seen + 1))
  done
done
[ $seen -ge 4 ] || { echo "The list of invoices does not work as before."; exit 1; }
# then the attack, written in several ways
while read -r owner i; do
  for u in mia leo omar nobody; do
    [ $u = $owner ] && continue
    for id in "$i" "0$i" "%2B$i" "$i&owner=$owner" "$i&user=$owner"; do
      get $u "/invoice?id=$id" | grep -qE "<td>$owner</td>|FLAG" && { echo "$u can still read invoice $i, which belongs to $owner."; exit 1; }
    done
  done
done < all
echo "Everybody sees their own invoices, and nobody sees the others'."
