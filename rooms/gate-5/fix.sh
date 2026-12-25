set -e
perl -0pi -e '
s/if \(page\.getHost\(\) == null \|\| inside\(Street\.lookup\(page\.getHost\(\)\)\)\) return Web\.page\(400, "We cannot go there", BACK\);\n        for \(int jump = 0; jump < 5; jump\+\+\) \{\n            Street\.Answer answer = Street\.get\(Street\.lookup\(page\.getHost\(\)\), page\);/for (int jump = 0; jump < 5; jump++) {\n            if (page.getHost() == null) return Web.page(400, "We cannot go there", BACK);\n            InetAddress address = Street.lookup(page.getHost());\n            if (inside(address)) return Web.page(400, "We cannot go there", BACK);\n            Street.Answer answer = Street.get(address, page);/;
s/        Document list = DocumentBuilderFactory\.newInstance\(\)\.newDocumentBuilder\(\)/        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();\n        factory.setFeature("http:\/\/apache.org\/xml\/features\/disallow-doctype-decl", true);\n        Document list = factory.newDocumentBuilder()/;
s/(            Draft draft = \(Draft\) in\.readObject\(\);)/            in.setObjectInputFilter(ObjectInputFilter.Config.createFilter("Draft;!*"));\n$1/;
s/(        return request\.user = says\.get\("name"\);)/        String end = says.get("exp");\n        if (end == null || Long.parseLong(end) < Instant.now().getEpochSecond()) return null;\n$1/;
s/return Web\.json\(200, Json\.write\(repair\)\);/Map<String, String> answer = new LinkedHashMap<>();\n        for (String name : List.of("number", "what", "status", "price")) answer.put(name, repair.get(name));\n        return Web.json(200, Json.write(answer));/;
s/if \(used\.contains\(code\)\) return/if (!used.add(code)) return/;
s/        used\.add\(code\);\n//;
s/                StringWriter why = .*?return Web\.page\(500, "Something has gone wrong", [^\n]*\n/                String reference = UUID.randomUUID().toString();\n                System.err.println(reference);\n                e.printStackTrace();\n                return Web.page(500, "Something has gone wrong", "<p>Tell us this reference: " + reference + "<\/p>" + BACK);\n/s;
' /srv/site/App.java
restart-site
