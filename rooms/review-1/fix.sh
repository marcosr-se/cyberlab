# Writes again only the methods that have the mistake: the good way of each one is in the machine
cd /home/student/shop
for f in /lab/pages/*.java; do awk '/^@/ { sub(/^@[A-Za-z]+/, ""); if ($0 ~ /^[+~]/) print substr($0, 2); next } { print }' "$f" > "${f##*/}"; done
