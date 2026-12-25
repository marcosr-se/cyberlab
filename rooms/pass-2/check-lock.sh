# The lock: it stops who tries, and not the person whose name is used
S=http://127.0.0.1
from() { ip=127.$((RANDOM % 200 + 20)).$((RANDOM % 250)).$((RANDOM % 250 + 2)); }
try() { curl -s -m 5 -o /dev/null -w '%{http_code}' --interface "$1" -d "user=$2" -d "password=$3" $S/login; }
from; a=$ip; from; b=$ip; from; c=$ip; from; d=$ip
[ "$(try "$a" leo leo-9Tq)" = 302 ] || { echo "Leo writes his password, for the first time today, and he cannot go in. If you have locked him with your tests, type restart-site."; exit 1; }
for i in 1 2 3 4; do [ "$(try "$a" leo "old-$i")" = 401 ] || { echo "Leo has failed only $i times, and the shop does not let him try any more. People need more than that: ten."; exit 1; }; done
[ "$(try "$a" leo leo-9Tq)" = 302 ] || { echo "Leo fails four times and then remembers his password, and he cannot go in."; exit 1; }
for i in $(seq 14); do code=$(try "$b" leo "word-$i"); done
[ "$code" = 429 ] || { echo "The same address has tried fourteen passwords with the name of Leo, and the shop goes on answering $code. After ten, it has to say 429."; exit 1; }
[ "$(try "$b" leo leo-9Tq)" = 429 ] || { echo "An address that has to wait writes the good password, and it goes in. Then it can go on trying."; exit 1; }
[ "$(try "$c" leo leo-9Tq)" = 302 ] || { echo "Somebody has failed many times with the name of Leo, and now Leo, from his house, cannot go in."; exit 1; }
i=0; for u in ada iker omar nina ruth paul jon eva max sofia luis ines hugo; do i=$((i + 1)); code=$(try "$c" $u summer2027); done
[ "$code" = 429 ] || { echo "The same address has tried one password with thirteen different names, and the shop goes on answering $code."; exit 1; }
for i in 1 2 3 4 5 6 7 8; do try "$d" sara "word-$i" > /dev/null; done; try "$d" tom tom-7Wz > /dev/null
for i in 1 2 3 4; do code=$(try "$d" sara "more-$i"); done
[ "$code" = 429 ] || { echo "Somebody fails eight times, goes in with their own account, and can begin to count from zero. A good password must not clean the count."; exit 1; }
[ "$(grep -v '^ *//' /srv/site/App.java | grep -c 'everyQuarter(')" -ge 2 ] || { echo "The count works. But nothing ever makes it forget: who fails ten times waits for ever. In main, use everyQuarter."; exit 1; }
echo "It stops who tries, it leaves the others alone, and it forgets after a while."
