set -e
mkdir -p /srv/not-public; cd /srv/site/public
for f in $(find . -type f | cut -d/ -f2-); do
  if [ "$f" != robots.txt ] && [ "$f" != index.html ] && ! grep -rq "\"/$f\"" .; then mkdir -p "/srv/not-public/$(dirname "$f")"; mv "$f" "/srv/not-public/$f"; fi
done
rmdir staff .git
echo 'User-agent: *' > robots.txt
perl -0pi -e '
s/(        if \(!file\.startsWith\(PUBLIC\) \|\| !Files\.exists\(file\)\) return nothing\(\);\n)/$1        if (request.path.contains("\/.")) return nothing();\n/;
s/ : list\(file\);/ : nothing();/;
s/(        return give\(file\);\n)/        if (!request.path.matches(".*\\\\.(html|png|txt)")) return nothing();\n$1/;
' /srv/site/App.java
[ "$(grep -c 'nothing();' /srv/site/App.java)" = 4 ]
restart-site
