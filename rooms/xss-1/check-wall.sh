# The second wall: a Content-Security-Policy in every page, that lets no program of the text run
U=http://localhost
for p in / "/search?q=lamp"; do
  policy=$(curl -s -i -m 5 "$U$p" | tr -d '\r' | grep -i '^content-security-policy:' | cut -d: -f2- | tr ';' '\n' | sed 's/^ *//')
  [ -n "$policy" ] || { echo "The page $p comes without the header Content-Security-Policy."; exit 1; }
  part() { echo "$policy" | grep -i "^$1 " || echo "$policy" | grep -i "^default-src "; }
  code=$(part script-src); style=$(part style-src)
  [ -n "$code" ] || { echo "In the page $p the policy does not say where the programs may come from. It needs a default-src, or a script-src."; exit 1; }
  case "$code" in *unsafe*|*\**|*data:*|*http:*|*https:*) echo "In the page $p the policy is too open for the programs: $code"; exit 1;; esac
  case "$style" in ""|*"'self'"*) ;; *) echo "In the page $p the policy does not let the browser bring the colours of the shop, /style.css: $style"; exit 1;; esac
done
echo "Every page has its second wall."
