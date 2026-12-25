# The code: long, for one person and for one time. And with a new password, the old sessions are over.
U=http://localhost; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; M=/var/log/site/emails.log
ask() { curl -s -m 5 -o /dev/null -d "user=$1" $U/forgot; grep "^To: $1 " $M | tail -1 | sed 's/.*code=//; s/ .*//'; }
change() { curl -s -m 5 -o /dev/null -w '%{http_code}' --data-urlencode "user=$1" --data-urlencode "code=$2" --data-urlencode "password=$3" $U/new-password; }
into() { curl -s -m 5 -o /dev/null -w '%{http_code}' -c "$D/jar" -d "user=$1" --data-urlencode "password=$2" $U/login; }
curl -s -m 5 -o /dev/null -c "$D/leo" -d "user=leo" -d "password=leo-9Tq" $U/login
one=$(ask tom); two=$(ask tom); other=$(ask sara)
[ -n "$one" ] && [ -n "$other" ] || { echo "A customer asks for a new password, and no email with a code goes out."; exit 1; }
[ "$one" != "$two" ] || { echo "Tom asks twice, and the two codes are the same."; exit 1; }
[ ${#two} -ge 20 ] || { echo "The code of Tom is $two. It is still so short that somebody can try them all."; exit 1; }
[ "$(change tom "$other" thief-1)" = 403 ] && [ "$(change tom "" thief-1)" = 403 ] || { echo "Somebody changes the password of Tom with a code that is not his."; exit 1; }
[ "$(change nobody77 "" thief-1)" = 403 ] || { echo "Somebody asks for a new password for a customer that does not exist. The answer has to be 403."; exit 1; }
[ "$(into tom thief-1)" = 401 ] || { echo "Somebody changes the password of Tom with a code that is not his."; exit 1; }
[ "$(change sara "$other" sara-new)" = 200 ] && [ "$(into sara sara-new)" = 302 ] || { echo "Sara writes the code of her email, and she does not get her new password."; exit 1; }
[ "$(change sara "$other" again-1)" = 403 ] || { echo "Sara has used her code, and it still works for somebody who finds it later in her email."; exit 1; }
three=$(ask sara); [ "$(change sara "$three" sara-4Kd)" = 200 ] || { echo "Sara asks for another code, and it does not work."; exit 1; }
curl -s -m 5 -b "$D/jar" $U/account | grep -q "Hello, sara" && { echo "Sara has a new password. But the session that was open before is still open, and perhaps it was not hers."; exit 1; }
[ "$(into sara sara-4Kd)" = 302 ] || { echo "Sara cannot log in with her new password."; exit 1; }
curl -s -m 5 -b "$D/leo" $U/account | grep -q "Hello, leo" || { echo "Sara has a new password, and now Leo is out too. Close only the sessions of Sara."; exit 1; }
echo "One code, one person, one time. And everybody else is out."
