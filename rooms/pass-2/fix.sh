set -e
perl -0pi -e '
s/LIMIT = 3;/LIMIT = 10;\n    static final Map<String, String> waiting = new ConcurrentHashMap<>();     \/\/ number -> user who still has to give the code/;
s/failures\.getOrDefault\(user, 0\) >= LIMIT\) return Web\.page\(429, .*?\);/failures.getOrDefault(request.address, 0) >= LIMIT) return Web.page(429, "Too many times", "<p>Wait a quarter of an hour.<\/p>");/;
s/failures\.merge\(user,/failures.merge(request.address,/; s/        failures\.remove\(user\);\n//;
s/(        web\.start\(80\);)/        everyQuarter(failures::clear);\n$1/;
s/        sessions\.put\(number, user\);/        (secrets.containsKey(user) ? waiting : sessions).put(number, user);/;
s/String user = sessions\.get\(number\);\n(        if \(user == null\) return Web\.redirect\("\/"\);\n        if \(!goodCode)/String user = waiting.remove(number);\n$1/;
s/<a href=\\"\/code\\">Try again/<a href=\\"\/\\">Begin again/;
s/(return Web\.page\(401, "That is not the code".*?\n)/$1        sessions.put(number, user);\n/;
' /srv/site/App.java
restart-site
