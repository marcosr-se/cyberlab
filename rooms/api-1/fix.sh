set -e
perl -0pi -e '
s/!order\.get\("customer"\)\.equals\(customer\)\) return error\(404, "you do not have that order"\);\n        return Web\.json\(200, Json\.write\(order\)\);/!order.get("customer").equals(customer)) return error(404, "you do not have that order");\n        Map<String, String> answer = new LinkedHashMap<>();\n        for (String name : List.of("number", "what", "price", "status", "courier")) answer.put(name, order.get(name));\n        return Web.json(200, Json.write(answer));/;
s/        row\.putAll\(Json\.read\(request\.text\)\);/        Map<String, String> sent = Json.read(request.text);\n        for (String name : List.of("name", "city")) if (sent.containsKey(name)) row.put(name, sent.get(name));/;
s/(static Web\.Reply oldOrder\(Web\.Request request\) throws Exception \{\n).*?\n    \}/$1        return order(request);\n    }/s;
' /srv/site/App.java
restart-site
