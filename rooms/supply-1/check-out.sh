p=/home/student/shop; c=/srv/central; [ -d $c ] || c=~/.central
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
cd $p || { echo "I cannot find ~/shop."; exit 1; }
cp -R $p "$d/shop"; cd "$d/shop" || exit 1
tree=$(mini-mvn tree 2> "$d/err") || { grep ERROR "$d/err"; exit 1; }
echo "$tree" | grep -qE ':(comons-lang3|logback-clasic|commons-codecs|mokito-core|httpclients5):' && { echo "pom.xml still asks for a library that only looks like a famous one."; exit 1; }
echo "$tree" | grep -qE ':(commons-csv|gson|junit-jupiter):' || { echo "You have also taken out a library that is the real one. Compare its two names with popular.txt."; exit 1; }
for g in web pdf mail dates text json; do echo "$tree" | grep -q " example\.$g:" || { echo "The shop needs a library of the group example.$g, and it is not in the tree any more."; exit 1; }; done
mini-mvn build > "$d/said" 2> "$d/err" || { tail -5 "$d/err"; exit 1; }
if ! (cd libs && sha256sum -c --ignore-missing $c/published.sha256) > "$d/sums" 2>/dev/null; then
  echo "This jar is still not the one that its authors published: $(grep FAILED "$d/sums" | cut -d: -f1 | head -1)."; echo "mini-mvn does not touch what is already in libs. Think of how to make it bring that jar again."; exit 1
fi
grep -qE 'downloaded|removed' "$d/said" && { echo "Almost. What is in libs is not yet what pom.xml asks for: run mini-mvn build."; exit 1; }
mini-mvn run > "$d/run" 2>&1 || { echo "The program does not start:"; head -3 "$d/run"; exit 1; }
grep -q 'nobody has looked at' "$d/run" && { echo "The program still says hello from a jar that nobody has looked at."; exit 1; }
echo "The impostor is out, every jar is the one of its authors, and the program works."
