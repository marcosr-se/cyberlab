set -e
perl -0pi -e '
s/(    \/\*\* Says to the browser which other website)/    static final Set<String> READERS = Set.of("https:\/\/m.lantern.example", "https:\/\/magazine.example");\n    static final Set<String> TALKERS = Set.of("https:\/\/lantern.example", "https:\/\/m.lantern.example");\n\n$1/;
s/(String origin = request\.header\("Origin"\);\n)        if \(origin != null\)/$1        reply.header("Vary", "Origin");\n        if (origin != null && READERS.contains(origin))/;
s/default-src \x27self\x27"/default-src \x27self\x27; frame-ancestors \x27none\x27"/;
s/(Web\.Reply chat\(Web\.Request request\) throws Exception \{\n)/$1        String origin = request.header("Origin");\n        if (origin == null || !TALKERS.contains(origin)) return Web.page(403, "This chat is only for our own pages", "");\n/;
' /srv/site/App.java
restart-site
