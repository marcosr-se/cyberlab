# The pages: nobody can put them inside of another page, and the old rule is still there
U=http://localhost
for p in / /orders; do
  r=$(curl -s -i -m 5 $U$p | tr -d '\r' | sed '/^$/q'); csp=$(echo "$r" | grep -i '^content-security-policy:' | cut -d: -f2- | tr 'A-Z' 'a-z')
  echo "$r" | head -1 | grep -q 200 || { echo "The page $p does not open."; exit 1; }
  if ! echo "$csp" | grep -q 'frame-ancestors'; then
    echo "$r" | grep -qiE '^x-frame-options: *(deny|sameorigin) *$' && echo "The page $p has X-Frame-Options, and it works. But that is the old way: say it in the Content-Security-Policy too, with frame-ancestors." || echo "Another website can put the page $p inside of its own, under a glass."
    exit 1
  fi
  echo "$csp" | grep -q "default-src 'self'" || { echo "The page $p has frame-ancestors, and it has lost the default-src 'self' that it had. They go in the same text, with a ; between them."; exit 1; }
  rule=$(echo "$csp" | tr ';,' '\n\n' | grep 'frame-ancestors' | head -1 | sed 's/^ *frame-ancestors *//; s/ *$//')
  case $rule in "'none'"|"'self'") ;; none|self) echo "In the page $p, $rule goes with its quotes: '$rule'. Without them, it is the name of a machine."; exit 1;;
    *) echo "In the page $p, frame-ancestors says: $rule. Nobody has to put our pages inside of theirs."; exit 1;; esac
done
echo "The pages of the shop are only seen in their own window."
