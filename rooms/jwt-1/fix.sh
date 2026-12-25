set -e
head -c 32 /dev/urandom | base64 > /srv/site/secret.txt
perl -0pi -e '
s/        String way = [^\n]*\n        if \("HS256"\.equals\(way\) && !part\[2\]\.equals\(sign\(part\[0\] \+ "\." \+ part\[1\]\)\)\) return null;\n        return Json\.read\(unpack\(part\[1\]\)\);/        if (!MessageDigest.isEqual(part[2].getBytes(), sign(part[0] + "." + part[1]).getBytes())) return null;\n        Map<String, String> says = Json.read(unpack(part[1]));\n        String end = says.get("exp");\n        if (end == null || Long.parseLong(end) < Instant.now().getEpochSecond()) return null;\n        return says;/;
s/(        says\.put\("role", role\);\n)/$1        says.put("exp", Instant.now().getEpochSecond() + 3600);\n/;
s/        if \(!"boss"\.equals\(card\.get\("role"\)\)\)/        String[] person = person(card.get("name"));\n        if (person == null || !person[1].equals("boss"))/;
' /srv/site/App.java
restart-site
