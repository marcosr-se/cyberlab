# The door of the tablets: a name and a code are two texts, and nothing else opens it
U=http://localhost/login; S=/srv/site/staff.json
try() { curl -s -m 5 -w '\n%{http_code}' -d "$1" $U; }
for p in ada leo nina; do
  code=$(grep "\"$p\"" $S | grep -o 'code":"[0-9]*' | cut -d'"' -f3); r=$(try "{\"name\":\"$p\",\"code\":\"$code\"}")
  echo "$r" | grep -q "\"$p\"" && [ "$(echo "$r" | tail -1)" = 200 ] || { echo "Now $p writes the good code, and the door does not open."; exit 1; }
  r=$(try "{\"name\":\"$p\",\"code\":\"0000\"}"); [ "$(echo "$r" | tail -1)" = 401 ] || { echo "Now $p writes 0000, which is a wrong code. The answer has to be 401."; exit 1; }
done
while IFS= read -r bad; do
  r=$(try "$bad"); case $(echo "$r" | tail -1) in
    200) echo "Somebody sends $bad    and the door opens."; exit 1;;
    500) echo "Somebody sends $bad    and the page fails. It should be a calm 400."; exit 1;; esac
done <<'N'
{"name":"ada","code":{"$ne":"0000"}}
{"name":"ada","code":{"$gt":""}}
{"name":"ada","code":{"$regex":"^[0-9]"}}
{"name":"ada","code":{"$exists":true}}
{"name":"ada","code":{"$nin":[]}}
{"name":{"$ne":"x"},"code":{"$ne":"x"}}
{"name":{"$in":["ada","leo"]},"code":{"$lt":"a"}}
{"name":"ada","code":["0000"]}
{"name":"ada","code":null}
{"name":"ada"}
{"code":"0000"}
{}
[]
hello
N
code=$(grep '"ada"' $S | grep -o 'code":"[0-9]*' | cut -d'"' -f3)
r=$(try "{\"name\":{\"\$regex\":\"^ad\"},\"code\":\"$code\"}"); [ "$(echo "$r" | tail -1)" != 200 ] || { echo "The code is a text now, but the name can still be an object: {\"\$regex\":\"^ad\"}. Look at the two."; exit 1; }
echo "A name and a code, and both of them are texts."
