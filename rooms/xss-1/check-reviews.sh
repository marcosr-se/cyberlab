# The reviews: what somebody writes comes out as they wrote it, and never as a piece of the page
U=http://localhost
plain() { sed "s/&lt;/</g; s/&gt;/>/g; s/&quot;/\"/g; s/&#39;/'/g; s/&#x27;/'/g; s/&amp;/\&/g"; }
send() { curl -s -m 5 -o /dev/null -w '%{http_code}' --data-urlencode "name=$1" --data-urlencode "website=" --data-urlencode "text=$2" $U/review; }
line() { curl -s -m 5 $U/ | grep "<b>$1</b>" | tail -1 | sed 's/^<li><b>[^<]*<\/b>: *//; s/<\/li>$//'; }
seen() { # name, text
  got=$(line "$1")
  [ -n "$got" ] || { echo "The review of $1 is not in the page any more, or it does not have its usual form."; exit 1; }
  case "$got" in *"<"*) echo "The review of $1 is: $2    and its < still arrives at the browser as a <, so it is part of the page."; exit 1;; esac
  [ "$(echo "$got" | plain)" = "$2" ] || { echo "The review of $1 is: $2    but the browser shows this: $(echo "$got" | plain)"; exit 1; }
}
seen Omar "The rain gauge arrived in two days."
seen Leo "The battery pack is good for all the tents, <big or small>, and it is not heavy."
i=0
for text in "It's good, and it doesn't break" "Better with 5 < 10 & 10 > 5" "<b>very</b> good" "<script>document.title = 1</script>" "<img src=a onerror=b>" "I write &lt; in my programs"; do
  i=$((i + 1)); [ "$(send "Tester$i" "$text")" = 302 ] || { echo "Somebody sends this review: $text    and the shop does not accept it. It is only a text."; exit 1; }
  seen "Tester$i" "$text"
done
echo "Everybody reads what each person wrote, with its < and all."
