set -e
perl -0pi -e '
s/(web\.get\("\/cancel", App::)cancel\);/$1askCancel);\n        web.post("\/cancel", App::cancel);/;
s/Order order = find\(request\.query\);/Order order = find(request.form);/;
s/(    \/\*\* The link of the email)/    static Web.Reply askCancel(Web.Request request) {\n        Order order = find(request.query);\n        if (order == null) return Web.page(404, "We do not have that order", "");\n        return Web.page("Cancel the order " + order.id() + "?", """\n            <form method="post" action="\/cancel">\n              <input type="hidden" name="order" value="%d">\n              <input type="hidden" name="key" value="%s">\n              <button>Yes, cancel it<\/button>\n            <\/form>""".formatted(order.id(), order.key()));\n    }\n\n$1/;
s/(<form method="post" action="\/address">\n)/$1              <input type="hidden" name="token" value="%s">\n/;
s/formatted\(list, Web\.escape\(addresses\.get\(session\.user\(\)\)\)\)/formatted(list, Web.escape(addresses.get(session.user())), session.token())/;
s/(        String address = request)/        if (!session.token().equals(request.form.get("token"))) return Web.page(403, "This form is not ours", "");\n$1/;
s/; HttpOnly"\)/; HttpOnly; SameSite=Lax")/;
' /srv/site/App.java
restart-site
