shop=/home/student/shop; d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cd $shop || { echo "I cannot find ~/shop."; exit 1; }
quiet() { gitleaks git --no-banner --redact -l fatal "$@" > /dev/null 2>&1; }
# 1. Both old keys are dead
page=$(curl -s -m 5 http://localhost/)
who=$(echo "$page" | grep '<td>active</td>' | grep -v '<td>today</td>' | sed 's|<tr><td>\([a-z]*\)</td>.*|\1|' | head -1)
[ -z "$who" ] || { echo "Quaypay still accepts the old key of $who. A finding is closed when its key is revoked, not before."; exit 1; }
for key in $(git log -p --all | grep -oE 'qp_live_[a-z0-9]{24}' | sort -u); do
  curl -s -m 5 -d "key=$key" http://localhost/try | grep -q 'This key works' && { echo "There is a key in the history that still works: the one that ends in ${key: -4}."; exit 1; }
done
# 2. The script of the team works, with the key from outside
script=$(git ls-files tools | grep '\.sh$' | head -1)
[ -n "$script" ] && [ -f "$script" ] || { echo "The script of the folder tools is not there any more, and the team needs it."; exit 1; }
[ -z "$(git status --porcelain -- tools .gitleaksignore)" ] || { echo "There are changes in tools or in .gitleaksignore that are not in a commit yet. Look with git status."; exit 1; }
mkdir "$d/bin"; printf '#!/bin/bash\necho "$*" >> "%s/asked"\n' "$d" > "$d/bin/curl"; chmod 755 "$d/bin/curl"
PATH="$d/bin:$PATH" QUAYPAY_KEY=key-from-outside bash "$script" 1203 > /dev/null 2> "$d/err" < /dev/null
grep -q 'key=key-from-outside' "$d/asked" 2>/dev/null || { echo "I put a key in the environment, in QUAYPAY_KEY, and $script did not send it."; head -2 "$d/err"; exit 1; }
grep -q 'order=1203' "$d/asked" || { echo "$script does not send the number of the order any more."; exit 1; }
# 3. The scan of a fresh copy, as the server does it
git clone -q $shop "$d/copy" 2>/dev/null && cd "$d/copy" || { echo "I cannot make a copy of the repository."; exit 1; }
if ! quiet; then
  n=$(gitleaks git -v --no-banner --no-color --redact 2>/dev/null | grep -c '^Fingerprint:')
  echo "gitleaks git still shows findings: $n. Remember that .gitleaksignore has to be in a commit too."; exit 1
fi
grep -q '^ *#' .gitleaksignore 2>/dev/null || { echo "The findings are closed, but .gitleaksignore does not say why. Write a comment for each one: next year nobody will remember."; exit 1; }
# 4. And it still barks at the new ones
git config user.name Check; git config user.email check@lantern.example
key() { echo "qp_live_$(LC_ALL=C tr -dc 'bcdfgjkqrstvwxz23456789' < /dev/urandom | head -c 24)"; }
i=0
for f in config/shop.properties docs/quaypay.md "$script" src/Payments.java docs/new.md; do
  i=$((i + 1)); mkdir -p "$(dirname "$f")"; echo "quaypay_key=$(key)" >> "$f"; git add -A; git commit -q --no-verify -m "new key $i"
  quiet --log-opts="-1" && { echo "Too quiet: I put a new key in $f, and gitleaks said nothing. Close only the three findings, one by one."; exit 1; }
done
echo "Both keys are revoked, the script works without a key inside, and the dog still barks at new ones."
