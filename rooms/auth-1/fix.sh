set -e
perl -0pi -e '
s/(static Web\.Reply logout\(Web\.Request request\) \{\n)/$1        sessions.remove(request.cookies.getOrDefault("session", ""));\n/;
s/        if \(!passwords\.containsKey\(user\)\) return Web\.page\(401.*?\n        if \(!passwords\.get\(user\)\.equals\(password\)\) return Web\.page\(401, "That is not the password"/        if (!password.equals(passwords.get(user))) return Web.page(401, "That user and that password do not go together"/;
s/        if \(!passwords\.containsKey\(user\)\) return Web\.page\(404.*?\n(.*?\n.*?\n.*?\n)/        if (passwords.containsKey(user)) {\n$1        }\n/;
s/String\.format\("%04d", new Random\(\)\.nextInt\(10_000\)\)/UUID.randomUUID().toString()/;
s/if \(!code\.equals\(codes\.get\(user\)\)\)/if (!codes.remove(user, code))/;
s/(        passwords\.put\(user, password\);\n)/$1        sessions.values().removeIf(user::equals);\n/;
' /srv/site/App.java
restart-site
