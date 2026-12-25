set -e
perl -0pi -e '
s/(Docs\.object\(request\.text\);\n)(        Map<String, Object> question = new HashMap<>\(\);)/$1        if (!(sent.get("name") instanceof String name) || !(sent.get("code") instanceof String code)) return error(400, "a name and a code, in two texts");\n$2/;
s/"name", sent\.get\("name"\)/"name", name/; s/"code", sent\.get\("code"\)/"code", code/;
s/  [A-Za-z]+: Int }/ }/;
s/(String asking\) throws Exception \{\n)(        switch)/$1        if (type.equals("Customer") && !field.equals("name") && !asking.equals(from.get("id"))) return null;\n$2/;
s/(Graph\.read\(request\.text\);\n)/$1        if (question.size() > 50 || question.depth() > 6) return error(400, "too many questions in one request");\n/;
' /srv/site/App.java
restart-site
