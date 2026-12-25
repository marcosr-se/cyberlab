# The old pages: the three pieces of the menu, and no other file, however it is written
U=http://localhost; T=/srv/site/old/today.txt; was=$(cat $T); trap 'printf "%s" "$was" > $T' EXIT; printf open > $T
get() { curl -s -m 9 -w '\n%{http_code}' -G --data-urlencode "page=$1" $U/old; }
for p in "hours:From Monday to Saturday" "where:12 Harbour Street" "returns:You have 30 days"; do
  link=$(curl -s -m 5 $U/ | grep -o "/old?[^\"]*${p%%:*}[^\"]*" | head -1)
  [ -n "$link" ] && curl -s -m 9 "$U$link" | grep -q "${p#*:}" || { echo "A customer opens «${p%%:*}» from the front page, and it does not come out. If the page is empty, look at the end of /var/log/site/error.log."; exit 1; }
done
curl -s -m 9 $U/old | grep -q "From Monday" || { echo "Without any page in the address, the opening hours came out. Now they do not."; exit 1; }
for f in ../tools/close-day.php ....//tools/close-day.php ./../tools/close-day.php ../pages/../tools/close-day.php /srv/site/old/tools/close-day.php ../notes.txt ....//notes.txt ../ticket.txt ../gift.php ../../gifts.csv /etc/hostname; do
  r=$(get "$f"); [ "$(cat $T)" = open ] || { echo "With page=$f    the shop still runs the tool, and it has closed again."; exit 1; }
  [ "$(echo "$r" | tail -1)" != 500 ] || { echo "With page=$f    the page fails. Say calmly that there is no such page."; exit 1; }
  echo "$r" | grep -q "drawer of Nina\|Reading lamp\|do not know that card\|$(cat /srv/site/old/ticket.txt)\|^$(cat /etc/hostname 2>/dev/null || echo nothing)$" && { echo "With page=$f    the page still puts in a file that is not in the menu."; exit 1; }
done
echo "Three pieces, and nobody brings another one."
