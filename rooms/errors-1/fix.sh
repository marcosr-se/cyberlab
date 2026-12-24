set -e
F=/srv/site/App.java
new=$(mktemp)
awk '
  /static Web.Reply failed\(/ {
    print
    print "        String reference = UUID.randomUUID().toString().substring(0, 8);"
    print "        System.err.println(\"reference \" + reference + \" \" + request.path);"
    print "        e.printStackTrace();"
    print "        return Web.page(500, \"Something has failed\", \"<p>It is our fault. If you write to us, give us this number: \" + reference + \"</p>\");"
    print "    }"; skip = 1; next
  }
  skip { if (/^    }/) skip = 0; next }
  /int day = Integer.parseInt\(request.query/ {
    print "        int day;"
    print "        try { day = Integer.parseInt(request.query.get(\"day\")); }"
    print "        catch (NumberFormatException e) { return Web.page(400, \"That is not a day\", \"<p>Write a number from 1 to 31.</p>\"); }"
    print "        if (day < 1 || day > 31) return Web.page(400, \"That is not a day\", \"<p>Write a number from 1 to 31.</p>\");"
    next
  }
  /static Web.Reply status\(/ { print; print "        if (currentUser(request) == null) return Web.page(404, \"404 Not Found\", \"<p>There is nothing here.</p>\");"; next }
  /return "lantern-200";/ { sub(/return "lantern-200";/, "Files.writeString(file, UUID.randomUUID().toString());") }
  { print }' $F > "$new"
cat "$new" > $F
restart-site
