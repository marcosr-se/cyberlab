set -e
F=/srv/site/App.java; new=$(mktemp)
awk '
  /total \+= pieces \* p.euros\(\);/ { print "            if (pieces < 0 || pieces > 20) return Web.page(400, \"We sell from 0 to 20 pieces of each product\", BACK);" }
  /if \(used.contains\(code\)\) \{/ { sub(/used.contains\(code\)/, "!used.add(code)") }
  /^        used.add\(code\);/ { next }
  { print }' $F > "$new"
cat "$new" > $F
restart-site
