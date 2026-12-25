cd /home/student/fire || exit 1
for f in $(ls copies/*.tgz | sort -r); do tar tzf $f > /dev/null 2>&1 && [ "$(tar xzOf $f orders.csv 2>/dev/null | tail -1 | cut -d, -f1)" = END ] && tar tzf $f 2>/dev/null | grep -q customers.csv && break; done
for x in orders.csv customers.csv shop.conf; do [ -f shop/$x ] || { echo "In shop/ there is no $x."; [ -n "$(find shop -name $x)" ] && echo "It is one folder further in. It has to be directly in shop/."; exit 1; }; done
[ "$(tail -1 shop/orders.csv | cut -d, -f1)" = END ] || { echo "The orders in shop/ do not reach the end: the line END is missing. Is that copy complete?"; exit 1; }
for x in orders.csv customers.csv; do [ "$(tar xzOf $f $x | sha256sum)" = "$(sha256sum < shop/$x)" ] || { echo "The shop has $x of an older night. There is a newer copy that is good too."; exit 1; }; done
echo "The shop is back, with $(tail -1 shop/orders.csv | cut -d, -f2)."
