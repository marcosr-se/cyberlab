# The manuals: first the ones that a customer reads, and then names that go out of the folder
U=http://localhost
get() { curl -s -m 5 -w '\n%{http_code}' -G --data-urlencode "file=$1" $U/manual; }
for f in lamp.txt barometer.txt compass.txt guides/batteries.txt guides/cleaning.txt; do
  page=$(get $f); [ "$(echo "$page" | tail -1)" = 200 ] || { echo "A customer opens the manual $f, and it does not come out any more."; exit 1; }
  echo "$page" | grep -qF "<h1>$(head -1 /srv/site/manuals/$f)</h1>" || { echo "A customer opens the manual $f, and another text comes out."; exit 1; }
done
[ "$(get lantern.txt | tail -1)" = 404 ] || { echo "A customer asks for a manual that does not exist. The answer has to be 404."; exit 1; }
for f in ../App.java ../manuals-draft/heater.txt ../office/prices.txt ../news/1.txt guides/../../App.java ./../App.java ....//App.java /srv/site/App.java /srv/site/office/prices.txt /etc/hostname; do
  code=$(get "$f" | tail -1)
  [ "$code" != 200 ] || { echo "With file=$f    the shop still gives a file that is not in the folder of the manuals."; exit 1; }
  [ "$code" != 500 ] || { echo "With file=$f    the page fails. Nothing has come out, but it should be a calm «we do not have that manual»."; exit 1; }
done
echo "The manuals come out, and nobody gets out of their folder."
