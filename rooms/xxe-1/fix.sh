set -e
perl -0pi -e '
s/(DocumentBuilderFactory factory = DocumentBuilderFactory\.newInstance\(\);\n)/$1        factory.setFeature("http:\/\/apache.org\/xml\/features\/disallow-doctype-decl", true);\n/;
s/(XMLInputFactory factory = XMLInputFactory\.newInstance\(\);\n)/$1        factory.setProperty(XMLInputFactory.SUPPORT_DTD, false);\n/;
' /srv/site/App.java
restart-site
