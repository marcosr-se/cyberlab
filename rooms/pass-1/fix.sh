set -e
S=/srv/site/App.java
# The class Slow
sed -i 's|ROUNDS = 1; .*|ROUNDS = 100_000;|; s|^\( *\)// GAP 2.*|\1new SecureRandom().nextBytes(salt);|; s|return false; .*GAP 3.*|return MessageDigest.isEqual(kept, now);|' $S
# New customers, and the login of both kinds
sed -i 's|keep(user, Fast.record(password));|keep(user, Slow.record(password));|; s|^\( *\)return Fast.matches(password, record);|\1if (record.startsWith("pbkdf2:")) return Slow.matches(password, record);\n&|' $S
# Old customers
sed -i 's|^\( *\)return Web.page("Hello, " + user.*|\1if (!record.startsWith("pbkdf2:")) keep(user, Slow.record(password));\n&|' $S
grep -c Slow $S
restart-site
