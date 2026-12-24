p=/home/student/shop; c=/srv/central; [ -d $c ] || c=~/.central
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cd $p || { echo "I cannot find ~/shop."; exit 1; }
cp -R $p "$d/shop"; cd "$d/shop" || exit 1
mini-mvn build > "$d/said" 2> "$d/err" || { echo "mini-mvn build does not end well:"; grep -E 'error:|ERROR' "$d/err" | head -4; exit 1; }
grep -qE 'downloaded|removed' "$d/said" && { echo "pom.xml has changed, and libs has not. Run mini-mvn build, and look at what it says."; exit 1; }
# normal use first, with other orders
printf '{"thing": "Boat", "euros": 40}\n{"thing": "Lamp", "euros": 37}\n' > data/orders.txt
mini-mvn run > "$d/run" 2>&1 || { echo "The program does not work with these libraries:"; grep -v '^ *at ' "$d/run" | head -3; exit 1; }
for line in '^Orders of 24 December' '^Page: .*Boat; Lamp' '^PDF: .*77 euros' '^Mail: .*report'; do
  grep -qE "$line" "$d/run" || { echo "The program does not say everything that it said before. I miss this line: $(echo "$line" | tr -d '^.*')"; exit 1; }
done
deps-check sbom/shop.json > "$d/flaws" || { echo "deps-check still finds something:"; grep '^LAB' "$d/flaws"; exit 1; }
if grep -E '<version>' pom.xml | grep -qE '[[(][^<]*,|LATEST|RELEASE|SNAPSHOT'; then
  echo "Clean today. But one library of pom.xml has no exact version, so tomorrow the program can be another one. deps-check does not look at that. You do."; exit 1
fi
mini-mvn tree | grep -qE ':(comons-lang3|logback-clasic|commons-codecs|mokito-core|httpclients5):' && { echo "The library that only looks like a famous one is still there."; exit 1; }
(cd libs && sha256sum -c --ignore-missing $c/published.sha256) > "$d/sums" 2>/dev/null || { echo "This jar is not the one that its authors published: $(grep FAILED "$d/sums" | cut -d: -f1 | head -1)."; exit 1; }
echo "No known flaws, every version is exact, and the program says the same as before."
