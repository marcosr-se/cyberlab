# The news: a page is a number
U=http://localhost
get() { curl -s -m 5 -w '\n%{http_code}' -G --data-urlencode "page=$1" $U/news; }
for n in 1 2 3; do
  page=$(get $n); [ "$(echo "$page" | tail -1)" = 200 ] && echo "$page" | grep -qF "<h1>$(head -1 /srv/site/news/$n.txt)</h1>" || { echo "A customer opens the page $n of the news, and it does not come out any more."; exit 1; }
done
[ "$(get 99 | tail -1)" = 404 ] || { echo "The page 99 does not exist. The answer has to be 404."; exit 1; }
for p in ../manuals-draft/heater ../office/prices ../manuals/lamp /srv/site/manuals/lamp 1/../../manuals/lamp; do
  code=$(get "$p" | tail -1)
  [ "$code" != 200 ] || { echo "With page=$p    the shop still gives a file that is not in the news."; exit 1; }
  [ "$code" != 500 ] || { echo "With page=$p    the page fails. It should be a calm 400 or 404."; exit 1; }
done
echo "The three pages come out, and nothing else does."
