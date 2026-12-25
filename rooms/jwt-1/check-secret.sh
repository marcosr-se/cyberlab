# The secret: long, not a word, and in use
U=http://localhost; F=/srv/site/secret.txt; s=$(tr -d ' \n\r' < $F)
grep -qx -- "$s" /root/files/words.txt && { echo "The secret of the shop is still one of the words of the list."; exit 1; }
[ ${#s} -ge 32 ] || { echo "The secret has ${#s} characters. With fewer than 32, a machine can try them all in its own house."; exit 1; }
[ "$(printf '%s' "$s" | fold -w1 | sort -u | wc -l)" -ge 10 ] || { echo "The secret is long, but it is almost always the same letter."; exit 1; }
rest=$(printf '%s' "$s" | tr A-Z a-z); while read -r w; do [ ${#w} -ge 4 ] && rest=${rest//$w/}; done < /root/files/words.txt; [ ${#rest} -ge 20 ] || { echo "The secret is made of words from the list. Let the machine choose it."; exit 1; }
[ "$(ls -l $F | cut -c5-10)" = ------ ] || { echo "Any user of the machine can read secret.txt. Only the shop needs it."; exit 1; }
card=$(curl -s -m 5 -i -d user=ruth -d password=ruth-7Kp $U/login | tr -d '\r' | sed -n 's/^[Ss]et-[Cc]ookie: card=\([^;]*\).*/\1/p')
[ -n "$card" ] || { echo "Ruth cannot log in."; exit 1; }
text=$(printf '%s' "$card" | cut -d. -f2 | tr '_-' '/+'); while [ $((${#text} % 4)) != 0 ]; do text="$text="; done; head=$(printf '%s' "$card" | cut -d. -f1 | tr '_-' '/+'); while [ $((${#head} % 4)) != 0 ]; do head="$head="; done
mine=$(java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab Card $F "$(printf '%s' "$head" | base64 -d)" "$(printf '%s' "$text" | base64 -d)")
[ "$mine" = "$card" ] || { echo "The new secret is in the file, but the shop goes on signing with the old one. It reads the file when it starts: restart-site."; exit 1; }
[ "$(curl -s -m 5 -o /dev/null -w '%{http_code}' -b "card=$card" $U/takings)" = 200 ] || { echo "Ruth logs in, and she does not see the takings of today."; exit 1; }
echo "Nobody finds that secret in a list."
