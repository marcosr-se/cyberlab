shop=/home/student/shop; d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cd $shop || { echo "I cannot find ~/shop."; exit 1; }
[ -f check.sh ] || { echo "I cannot find ~/shop/check.sh."; exit 1; }
[ -x check.sh ] || { echo "check.sh has no permission to run yet."; exit 1; }
git config core.hooksPath > /dev/null || {
  [ -f .git/hooks/pre-commit ] || { echo "I cannot find the hook, .git/hooks/pre-commit. Its name has no ending."; exit 1; }
  [ -x .git/hooks/pre-commit ] || { echo "The hook has no permission to run, so Git does not use it."; exit 1; }
}
grep -qE '(~|\$HOME|/home/student)/shop' check.sh .git/hooks/pre-commit 2>/dev/null && { echo "Your script always goes to ~/shop. On the server the folder has another name, and in my copy too. Git already starts the hook in the right place."; exit 1; }
cp -R $shop "$d/shop"; cd "$d/shop" || exit 1
# what the student has not put in a commit yet is part of the work: here it goes in without passing by the hook
git add -A && git commit -q --no-verify -m "Work in progress" > /dev/null 2>&1
key() { echo "qp_live_$(LC_ALL=C tr -dc 'bcdfgjkqrstvwxz23456789' < /dev/urandom | head -c 24)"; }
try() { before=$(git rev-parse HEAD); git add -- "$@"; git commit -q -m "Try" > "$d/said" 2>&1 < /dev/null; [ "$(git rev-parse HEAD)" != "$before" ]; }
undo() { git reset -q --hard; }
gets_in() { what=$1; shift; try "$@" || { echo "I tried a commit with $what, and it does not get in. This is what it says:"; grep -v '^ *$' "$d/said" | head -8; exit 1; }; }
stays_out() { what=$1; shift; git add -- "$@"; ./check.sh > /dev/null 2>&1 < /dev/null && { echo "I put $what in the next commit, and ./check.sh ends with 0, as if everything was right."; exit 1; }
  try "$@" && { echo "I tried a commit with $what, and it got in."; exit 1; }; undo; }
page() { printf 'public class %s {\n    static Web.Reply show(Web.Request request) {\n        try {\n            return Web.page("Hello", "<p>Hello</p>");\n        } catch (Exception e) {\n%s\n        }\n    }\n}\n' "$1" "$2" > "src/$1.java"; }
echo "Thank you." >> README.md; gets_in "one more line in the README" README.md
page News '            return App.failed(request, e);'; gets_in "a new page that is right" src/News.java
echo "quaypay.key=$(key)" >> config/shop.properties; stays_out "a new key in config/shop.properties" config/shop.properties
echo "QUAYPAY_KEY=$(key)" >> docs/quaypay.md; stays_out "a new key in docs/quaypay.md" docs/quaypay.md
page Photos '            return Web.page(500, "Error", "<p>" + e.getMessage() + "</p>");'; stays_out "a page that shows the text of the exception" src/Photos.java
page Map '            return App.failed(request, e);'; printf '#!/bin/bash\nTOKEN=%s\n' "$(key)" > tools/map.sh; stays_out "a good page and a script with a key, together" src/Map.java tools/map.sh
echo "Good night." >> README.md; gets_in "a normal change, after the bad ones" README.md
echo "Seven commits: the three normal ones got in, and the four bad ones did not."
