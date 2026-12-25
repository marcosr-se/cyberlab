# The limit: the questions of the app pass, and the giant ones do not
U=http://localhost/graphql; key=$(grep ',ada-m$' /srv/site/keys.csv | cut -d, -f1)
ask() { curl -s -m 9 -w '\n%{http_code}' -H "Authorization: Bearer $key" -d "{\"query\":\"$(printf '%s' "$1" | sed 's/"/\\"/g')\"}" $U; }
good() { r=$(ask "$1"); [ "$(echo "$r" | tail -1)" = 200 ] && echo "$r" | grep -q '"data"' || { echo "$2"; exit 1; }; }
coupon=$(grep -o 'LAMP-[0-9]*' /srv/site/coupons.json | head -1)
good "{ coupon(code: \"$coupon\") }" "Somebody asks for one coupon, and the shop does not answer."
good '{ me { name city phone orders { number what price courier } } product(name: "barometer") { name price reviews { stars text by { name } } } }' "The first screen of the app asks for 17 fields in 4 levels, and now it does not work."
good "{ $(for i in $(seq 1 40); do echo "a$i: coupon(code: \"X-$i\")"; done) }" "A question with 40 fields does not pass. The limit is 50."
good '{ me { orders { customer { orders { customer { name } } } } } }' "A question with 6 levels does not pass. The limit is 6, and that one is good."
bad() { r=$(ask "$1"); case $(echo "$r" | tail -1) in 200) echo "$2"; exit 1;; 500) echo "With a giant question the page fails. It should be a calm 400."; exit 1;; esac; }
bad "{ $(for i in $(seq 1 199); do echo "a$i: coupon(code: \"X-$i\")"; done) z: coupon(code: \"$coupon\") }" "Somebody tries 200 coupons in one request, and the shop answers the 200."
bad "{ product(name: \"barometer\") { $(for i in $(seq 1 90); do echo "a$i: price"; done) } }" "The 90 fields of this question are inside of another one, and nobody has counted them."
bad '{ me { orders { customer { orders { customer { orders { customer { orders { customer { name } } } } } } } } } }' "A question with 10 levels passes. Each level multiplies the work of the one before."
echo "The app asks what it needs, and nobody asks two hundred things at the same time."
