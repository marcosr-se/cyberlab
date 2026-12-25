set -e
perl -0pi -e '
s/        web\.get\("\/all-bookings".*?\n//;
s/web\.get\("\/cancel"/web.post("\/cancel"/;
s/(static Web\.Reply logout\(Web\.Request request\) \{\n)/$1        sessions.remove(request.cookies.getOrDefault("session", ""));\n/;
s/Statement ask = db\.createStatement\(\)\) \{\n            ResultSet row = ask\.executeQuery\("(SELECT name, place.*?LIKE )\x27%" \+ name \+ "%\x27 ORDER BY name"\);/PreparedStatement ask = db.prepareStatement("$1? ORDER BY name")) {\n            ask.setString(1, "%" + name + "%");\n            ResultSet row = ask.executeQuery();/;
s/if \(!Files\.isRegularFile\(file\)\)/if (!file.startsWith("papers") || !Files.isRegularFile(file))/;
s/row\.getString\("author"\) \+ "<\/b>: " \+ row\.getString\("text"\)/Web.escape(row.getString("author")) + "<\/b>: " + Web.escape(row.getString("text"))/;
s/(Reply booking\(.*?)if \(b == null\)/$1if (b == null || !(b.owner().equals(session.user()) || session.user().equals("office")))/s;
s/"<p><a href=\\"\/cancel\?id=" \+ b\.id\(\) \+ "\\">Cancel it<\/a><\/p>"/"<form method=\\"post\\" action=\\"\/cancel\\"><input type=\\"hidden\\" name=\\"id\\" value=\\"" + b.id() + "\\"><input type=\\"hidden\\" name=\\"token\\" value=\\"" + session.token() + "\\"><button>Cancel it<\/button><\/form>"/;
s/(Reply cancel\(.*?)Booking b = find\(request\.query\.get\("id"\)\);/$1if (!session.token().equals(request.form.get("token"))) return Web.page(403, "This form does not come from our page", "");\n        Booking b = find(request.form.get("id"));/s;
' /srv/site/App.java
restart-site
