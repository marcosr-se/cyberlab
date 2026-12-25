# The cookie: it does not travel with the forms of other websites
c=$(curl -s -i -m 5 -d "user=leo" -d "password=leo-9Tq" http://localhost/login | tr -d '\r' | grep -i '^set-cookie: *session=' | tr 'A-Z' 'a-z')
[ -n "$c" ] || { echo "Leo cannot log in any more."; exit 1; }
echo "$c" | grep -q 'httponly' || { echo "The cookie does not have HttpOnly any more. It has to keep it."; exit 1; }
echo "$c" | grep -qE 'samesite=(lax|strict)' || { echo "The cookie of the session does not say when it can travel: it has no SameSite=Lax"; exit 1; }
echo "The cookie stays at home when the form is of another website."
