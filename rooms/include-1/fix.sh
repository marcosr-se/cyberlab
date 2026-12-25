set -e
perl -0pi -e 's/include "pages\/" \. \$page;/\$pages = ["hours.php", "where.php", "returns.php"];\nif (in_array(\$page, \$pages, true)) {\n    include "pages\/" . \$page;\n} else {\n    http_response_code(404);\n    echo "<p>We do not have that page.<\/p>";\n}/' /srv/site/old/index.php
perl -pi -e 's/md5\(\$code\) == \$saved/md5(\$code) === \$saved/' /srv/site/old/gift.php
perl -0pi -e '
s/        name = name\.replace.*?(        name = URLDecoder[^\n]*\n)        if \(!Pattern[^\n]*\n/$1        if (!name.matches("[a-z ]+[.]txt")) return Web.page(400, "Not that one", "");\n/s;
s/\.\\n" \+ message \+ "\\n/.\\n{{message}}\\n/;
s/(        String text = Template\.fill)/        values.put("message", message);\n$1/;
' /srv/site/App.java
restart-site
