set -e
perl -0pi -e '
s/(static String home\(Web\.Request request\) \{\n).*?\n    \}/$1        return settings.get("home");\n    }/s;
s/return all\.split\(","\)\[0\]\.strip\(\);/return all.substring(all.lastIndexOf(\x27,\x27) + 1).strip();/;
s/return request\.path \+ " " \+ request\.query;/return request.path + " " + request.query + " " + language(request);/;
s/return request\.path\.equals\("\/lamps"\) \|\|[^\n]*/return reply.headers.getOrDefault("Cache-Control", "").startsWith("public");/;
s/(me\.get\("phone"\) \+ "<\/p>"\));/$1\n            .header("Cache-Control", "private, no-store");/;
' /srv/site/App.java
restart-site
