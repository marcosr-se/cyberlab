# The brake: it counts the address that the cache has written, and not the ones that the visitor writes
S=http://127.0.0.1
from() { ip=127.$((RANDOM % 200 + 20)).$((RANDOM % 250)).$((RANDOM % 250 + 2)); }
try() { local a=$1 p=$2; shift 2; curl -s -m 5 -o /dev/null -w '%{http_code}' --interface "$a" "$@" -d user=leo -d "password=$p" $S/login; }
from; a=$ip; from; b=$ip; from; c=$ip; from; d=$ip
[ "$(try "$a" leo-9Tq)" = 302 ] || { echo "Leo writes his good password, for the first time, and he cannot go in. If you have tried many times, type restart-site and check again."; exit 1; }
for i in $(seq 13); do code=$(try "$b" "word-$i"); done
[ "$code" = 429 ] || { echo "The same visitor fails thirteen times, without any trick, and the shop still answers $code."; exit 1; }
[ "$(try "$a" leo-9Tq)" = 302 ] || { echo "Somebody has failed many times from another house, and now Leo cannot go in from his. Do all the visitors count together? For the shop, request.address is always the one of the cache."; exit 1; }
for i in $(seq 13); do code=$(try "$c" "word-$i" -H "X-Forwarded-For: 203.0.113.$i"); done
[ "$code" = 429 ] || { echo "The same visitor writes a new address in X-Forwarded-For each time, and has already tried thirteen passwords. The shop answers $code, and it has to be 429."; exit 1; }
for i in $(seq 13); do try "$d" "word-$i" -H "X-Forwarded-For: $a" > /dev/null; done
[ "$(try "$a" leo-9Tq)" = 302 ] || { echo "Somebody writes the address of Leo in X-Forwarded-For and fails thirteen times. Now the one who has to wait is Leo."; exit 1; }
from; for i in $(seq 13); do code=$(try "$ip" "word-$i" -H "X-Forwarded-For: 203.0.113.$i, 10.0.0.$i"); done
[ "$code" = 429 ] || { echo "Somebody writes two addresses in X-Forwarded-For, and the brake does not see them. The good one is always the LAST one."; exit 1; }
echo "Only what our own cache has written counts."
