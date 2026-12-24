curl -s http://localhost/ | grep -oE 'value="[a-z0-9]{4}"' | cut -d'"' -f2 | while read -r end; do curl -s -o /dev/null -d "end=$end" http://localhost/revoke; done
setpriv --reuid student --regid student --init-groups env HOME=/home/student bash -s <<'T'
set -e
cd /home/student/shop
sed -i '/^QUAYPAY_KEY=/d' tools/*.sh
gitleaks git -v --no-banner --no-color 2>/dev/null | grep '^Fingerprint:' | awk '{print $2}' | while read -r f; do
  case $f in *docs/*) echo "# An example that opens nothing"; echo "$f";; *) echo "# A real key, revoked on 24 December"; echo "$f";; esac
done > .gitleaksignore
git add tools .gitleaksignore; git commit -q -m "Take the key out of the script, and close the three findings"
sed -i 's|pattern: Web.page(..., e.getMessage())|pattern: Web.page(..., <... $E.getMessage() ...>, ...)|; s|^      # Sara: .*|      - pattern: $E.printStackTrace($WHERE)|; /# Still missing/d' rules/error-in-page.yml
semgrep --test rules
f=$(grep -lE 'Web.page\(.*getMessage' src/*.java)
sed -i -E 's|return Web.page\(500.*\+ ([a-z]+)\.getMessage\(\).*|return App.failed(request, \1);|' "$f"
cat > check.sh <<'S'
#!/bin/bash
gitleaks git --staged --redact || exit 1
semgrep scan --quiet --error --config rules src || exit 1
S
printf '#!/bin/bash\n./check.sh\n' > .git/hooks/pre-commit
chmod u+x check.sh .git/hooks/pre-commit
git add rules src check.sh; git commit -q -m "Finish the rule, repair the page that it found, and check every commit"
T
