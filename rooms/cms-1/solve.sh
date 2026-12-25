cd ~/blog
for p in $(cat switched-on.txt); do
  mine=$(grep "^Version:" site/wp-content/plugins/$p/$p.php | cut -d' ' -f2); l=$(grep "^$p," notices.csv); good=$(echo "$l" | cut -d, -f2)
  [ -n "$l" ] && [ "$good" != "$mine" ] && [ "$good" != none ] && [[ $l == *,yes ]] && echo "first=$p"
done
echo "changed=$(diff -rq clean site | grep differ | sed 's/.* and site\///; s/ differ//')"
echo "stray=$(find site/wp-content/uploads -name '*.php' | sed 's/.*\///')"
echo "admin=$(grep administrator users.csv | grep -v '^ada,' | cut -d, -f1)"
l() { grep "$1" steps.txt | cut -d. -f1; }
echo "order=$(l 'Copy the files')$(l 'Update the test')$(l 'Look at the shop')$(l 'Update the real')$(l 'Look at the real')"
