set -e
perl -0pi -e '
s/<\/b>: " \+ r\.text\(\) \+/<\/b>: " + Web.escape(r.text()) +/;
s/value=\\"" \+ text \+ "/value=\\"" + Web.escape(text) + "/; s/Reviews with: " \+ text \+ "/Reviews with: " + Web.escape(text) + "/;
s/if \(!r\.website\(\)\.isEmpty\(\)\)/if (r.website().startsWith("https:\/\/") || r.website().startsWith("http:\/\/"))/;
s/return reply;/return reply.header("Content-Security-Policy", "default-src \x27self\x27");/;
' /srv/site/App.java
[ "$(grep -o 'Web.escape(' /srv/site/App.java | wc -l)" -eq 5 ]
restart-site
