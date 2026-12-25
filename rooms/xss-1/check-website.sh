# The website of each customer: a link only if it goes to a website
U=http://localhost
send() { curl -s -m 5 -o /dev/null --data-urlencode "name=$1" --data-urlencode "website=$2" --data-urlencode "text=Good" $U/review; }
line() { curl -s -m 5 $U/ | grep "$1<" | tail -1; }
line Ada | grep -q '<a href="https://ada.example/tents">Ada</a>' || { echo "The link of Ada, https://ada.example/tents, does not work any more."; exit 1; }
line Sara | grep -q '<a href="http://sara.example">Sara</a>' || { echo "The link of Sara, http://sara.example, does not work any more."; exit 1; }
send Reader1 "https://nina.example/a?b=1&c=2"
line Reader1 | grep -q '<a href="https://nina.example/a?b=1&amp;c=2">' || { echo "Somebody gives the website https://nina.example/a?b=1&c=2    and the link does not come out well."; exit 1; }
i=1
for w in "javascript:document.title=1" "JavaScript:document.title=1" "javascript:go('https://nina.example')" "data:text/html,hello" "vbscript:x" "file:///etc/hostname"; do
  i=$((i + 1)); send "Reader$i" "$w"; got=$(line "Reader$i")
  [ -n "$got" ] || { echo "Somebody gives this website: $w    and their review does not come out. It should, with the name and without a link."; exit 1; }
  case "$got" in *"href="*) echo "Somebody gives this website: $w    and the page makes a link with it. It does not go to a website."; exit 1;; esac
done
echo "The links go to websites, and to nothing else."
