set -e
perl -0pi -e '
s/LIKE \x27%" \+ text \+ "%\x27 ORDER BY name";\n(.*?)Statement ask = db\.createStatement\(\)\) \{\n\s*note\(sql\);\n(\s*)return table\("Results for " \+ text, ask\.executeQuery\(sql\)\);/LIKE ? ORDER BY name";\n$1PreparedStatement ask = db.prepareStatement(sql)) {\n$2ask.setString(1, "%" + text + "%");\n$2note(ask);\n$2return table("Results for " + text, ask.executeQuery());/s;
s/ORDER BY " \+ sort;/ORDER BY " + (sort.equals("price") ? "price" : "name");/;
s/VALUES \(" \+ product \+ ", \x27" \+ text \+ "\x27\)";\n(.*?)Statement ask = db\.createStatement\(\)\) \{\n(\s*)note\(sql\);\n\s*ask\.executeUpdate\(sql\);/VALUES (?, ?)";\n$1PreparedStatement ask = db.prepareStatement(sql)) {\n$2ask.setInt(1, product);\n$2ask.setString(2, text);\n$2note(ask);\n$2ask.executeUpdate();/s;
' /srv/site/App.java
[ "$(grep -c 'prepareStatement(sql)' /srv/site/App.java)" = 3 ]
restart-site
