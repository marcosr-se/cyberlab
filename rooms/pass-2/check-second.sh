# The second step: without the code there is no session
S=http://127.0.0.1; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; ip=127.$((RANDOM % 200 + 20)).$((RANDOM % 250)).$((RANDOM % 250 + 2))
ask() { j=$1; shift; curl -s -m 5 --interface $ip -b "$D/$j" -c "$D/$j" "$@"; }
code() { (cd /srv/site && java -XX:TieredStopAtLevel=1 -cp /usr/local/lib/lab App.java phone mia 2>/dev/null); }
[ "$(ask leo -o /dev/null -w '%{http_code}' -d user=leo -d password=leo-9Tq $S/login)" = 302 ] && ask leo $S/account | grep -q "Hello, leo" || { echo "Leo, who does not have the second step, cannot go in any more. If you have locked him with your tests, type restart-site."; exit 1; }
ask mia -o /dev/null -d user=mia -d password=mia123 $S/login
ask mia $S/account | grep -q "Hello, mia" && { echo "Somebody has the password of Mia, and not her telephone. They write the password, they open /account, and they are in."; exit 1; }
now=$(code); [ ${#now} = 6 ] || { echo "The command phone does not give a code any more. Leave the methods code and goodCode as they were."; exit 1; }
ask mia -o /dev/null -d "code=$now" $S/code; ask mia $S/account | grep -q "Hello, mia" || { echo "Mia writes her password and the code of her telephone, and she does not go in."; exit 1; }
ask bad -o /dev/null -d user=mia -d password=mia123 $S/login; wrong=$(printf '%06d' $(((10#$now + 77777) % 1000000)))
for i in 1 2 3 4 5 6 7 8; do ask bad -o /dev/null -d "code=$wrong" $S/code; done
ask bad $S/account | grep -q "Hello, mia" && { echo "With a wrong code, somebody goes in."; exit 1; }
now=$(code); ask bad -o /dev/null -d "code=$now" $S/code; ask bad $S/account | grep -q "Hello, mia" && { echo "Somebody with the password of Mia tries eight codes, and can go on trying until one is good. After a wrong code, they have to begin again from the password."; exit 1; }
[ "$(ask none -o /dev/null -w '%{http_code}' -d "code=$now" $S/code)" != 500 ] || { echo "Somebody opens /code without any password before, and the page fails."; exit 1; }
echo "Two steps, and no way round the second one."
