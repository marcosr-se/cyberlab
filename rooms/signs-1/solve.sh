cd ~/signs
echo "walk=$(grep -iE '(\.|%2e)(\.|%2e)(/|%2f)' web.log | grep ' 200 ' | cut -d' ' -f2 | sort -u)"
echo "stranger=$(tail -n +2 forms.csv | grep -v -E 'https://(www|pay)\.lantern\.example,' | grep ',200$' | cut -d, -f2)"
ip=$(grep ',/forgot,' names.csv | cut -d, -f2 | sort | uniq -c | sort -nr | head -1 | sed 's/^ *[0-9]* //')
echo "names=$(grep ",$ip," names.csv | grep -c 'we have sent')"
m=$(grep renameat shares.log | cut -d: -f1,2 | sort | uniq -c | sort -nr | head -1 | sed 's/^ *[0-9]* //')
echo "folder=$(grep "^$m" shares.log | grep renameat | grep -v photos | cut -d'|' -f3 | sort -u)"
row() { grep -E "^[^,]*,$1," programs.csv; }
grep ',root,bash$' programs.csv | while IFS=, read -r _ _ up _; do
  row "$up" | grep -q ',sudo$' && continue
  up=$(row "$up" | cut -d, -f3); echo "climb=$(row "$up" | cut -d, -f4)"
done
mac=$(grep '^10.13.0.1 ' neighbours-tuesday.txt | cut -d' ' -f5)
echo "middle=$(grep "$mac" neighbours-tuesday.txt | grep -v '^10.13.0.1 ' | cut -d' ' -f1)"
echo "first=CBDA"
grep ',done$' machines.csv | cut -d, -f2,3 | sort | uniq -c | grep -v ' 1 ' | sed 's/^ *[0-9]* /twice=/; s/,.*//'
eight=
for i in 1 2 3 4 5 6 7 8; do
  for w in 'A:%27' 'B:script' 'C:%2e%2e' 'D:Origin' 'E:is taken' 'F:renameat' 'G:account root' 'H:is at' 'I:signature' 'J:TLS 1.0' 'K:resolver' 'L:segfault'; do
    grep -q "${w#*:}" desk/$i.txt && eight=$eight${w%%:*}
  done
done
echo "eight=$eight"
