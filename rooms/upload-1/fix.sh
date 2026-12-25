set -e
perl -0pi -e '
s/String file = photo\.name\(\);/byte[] data = photo.data();\n        if (data.length > 2_000_000 || !Arrays.equals(Arrays.copyOf(data, 8), PNG)) return Web.page(400, "We need a photo in PNG, of up to 2 MB", "");\n\n        String file = UUID.randomUUID() + ".png";/;
s/(return new Web\.Reply\(200, Files\.readAllBytes\(file\), type\));/$1.header("X-Content-Type-Options", "nosniff");/;
' /srv/site/App.java
[ "$(grep -cE 'copyOf|randomUUID\(\) \+ "\.png"|nosniff' /srv/site/App.java)" = 3 ]
restart-site
