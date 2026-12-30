# These visits are not of the guard: the record of the website stays as it was
L=/var/log/site/access.log; cp $L /run/lab/visits 2>/dev/null; trap 'cat /run/lab/visits > $L' EXIT
IFS=';' read -r box page < /run/lab/case
for p in / /lamps /calculator /ask "/$page" /nothing-here; do
  h=$(curl -s -m 5 -D - -o /dev/null "http://localhost$p" | tr -d '\r' | tr 'A-Z' 'a-z')
  csp=$(echo "$h" | sed -n 's/^content-security-policy: *//p')
  [ -n "$csp" ] || { echo "The page $p goes out without a Content-Security-Policy. Is there a place where all the pages go through?"; exit 1; }
  for d in default-src frame-ancestors form-action base-uri; do
    echo "$csp" | tr ';' '\n' | grep -qE "^ *$d +('self'|'none')( |$)" || { echo "In the Content-Security-Policy of $p, $d does not say 'self' or 'none'."; exit 1; }
  done
  echo "$csp" | tr ';' '\n' | grep -qE "^ *(default-src|style-src) +'self'" || { echo "With this policy, the page $p cannot use its own style."; exit 1; }
  echo "$csp" | tr ';' '\n' | grep -qE "^ *form-action +'self'" || { echo "With this policy, the forms of the shop cannot be sent. form-action needs 'self'."; exit 1; }
  echo "$csp" | grep -qE "unsafe-|\*" && { echo "The policy of $p has a hole: an unsafe-… or a *."; exit 1; }
  echo "$h" | grep -q '^x-content-type-options: *nosniff' || { echo "The page $p does not say nosniff."; exit 1; }
done
echo "All the pages carry them, also the one that says 404."
