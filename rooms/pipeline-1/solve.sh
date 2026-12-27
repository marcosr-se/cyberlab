cd /home/student/shop
bad=$(git log --oneline | grep 'Take the key out' | cut -d' ' -f1)
key=$(git show "$bad" | grep '^-quaypay.key' | cut -d= -f2)
echo "flag=$(curl -s -d "key=$key" http://localhost/try | grep -oE 'FLAG\{[0-9a-f]+\}')"
echo "where=C"
for f in $(gitleaks git -v --no-banner --no-color 2>/dev/null | grep '^File:' | awk '{print $2}'); do
  [ -f "$f" ] || continue
  k=$(grep -oE 'qp_live_[a-z0-9]+' "$f" | head -1)
  curl -s -d "key=$k" http://localhost/try | grep -q 'This key works' && [ "$k" != "$key" ] && echo "second=$f"
done
d=$(mktemp -d); cp rules/error-in-page.yml "$d/r.yml"
sed -i 's|pattern: Web.page(..., e.getMessage())|pattern: Web.page(..., <... $E.getMessage() ...>, ...)|' "$d/r.yml"
echo "place=$(semgrep scan --quiet --config "$d/r.yml" src | grep -oE '[A-Z][a-z]+\.java')"
echo "tag=lantern-tools/setup-scanners"
# These are worked out from the lesson, not from the machine.
echo "button=3021"
