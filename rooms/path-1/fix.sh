set -e
perl -0pi -e '
s/Path file = MANUALS\.resolve\(name\);\n(\s*)if \(!Files/Path file = MANUALS.resolve(name).normalize();\n$1if (!file.startsWith(MANUALS) || !Files/;
s/String page = (request\.query\.getOrDefault\("page", "1"\));/int page = Integer.parseInt($1);/;
' /srv/site/App.java
[ "$(grep -cE 'normalize\(\)|startsWith\(MANUALS\)|parseInt' /srv/site/App.java)" = 3 ]
chmod 750 /srv/site/office
restart-site
