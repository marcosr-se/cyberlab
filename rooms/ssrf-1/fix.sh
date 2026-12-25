set -e
perl -0pi -e '
s/\/parcel\?from=http:\/\/parcels\.example\/track\/1042">/\/parcel?number=1042">/;
s/(Web\.Reply parcel\(Web\.Request request\) \{\n)(.*?)fetch\(request\.query\.getOrDefault\("from", ""\)\)/$1        String number = request.query.getOrDefault("number", "");\n        if (!number.matches("[0-9]+")) return Web.page(400, "That is not the number of a parcel", "");\n$2fetch("http:\/\/parcels.example\/track\/" + number)/s;
s/(InetAddress address = Street\.lookup\(page\.getHost\(\)\);\n)/$1            if (inside(address)) throw new IOException("that machine is inside");\n/;
s/(    \/\*\* Goes to an address)/    static boolean inside(InetAddress a) {\n        return a.isLoopbackAddress() || a.isAnyLocalAddress() || a.isSiteLocalAddress() || a.isLinkLocalAddress();\n    }\n\n$1/;
' /srv/site/App.java
restart-site
