cd /home/student/map || exit 1
export MAP=$PWD
m=$(reach office servers 443 2>&1) || { echo "$m"; exit 1; }
# what is needed has to get there
while IFS=, read -r a b p why; do reach $a $b $p | grep -q '^YES' || { echo "This does not get there any more: $why ($a, $b, $p)."; reach $a $b $p | sed 's/^NO *//'; exit 1; }; done < <(tail -n +2 needs.csv)
# and nothing else
for a in internet guests cameras dmz office servers visitor-1 camera-2 website panel pc-ada printer; do
  for b in servers dmz office cameras guests internet; do
    for p in 22 53 80 443 445 554 5432 9100 31337; do
      r=$(reach $a $b $p); [[ $r == NO* || $r == *"same zone"* ]] && continue
      z=$(grep "^$a," devices.csv | cut -d, -f2); grep -qE "^($a|${z:-$a}),$b,$p," needs.csv && continue
      echo "From $a you can get to $b, port $p, and nobody needs it."; sed 's/^YES *//' <<< "$r"; exit 1
    done
  done
done
echo "Everything that is needed gets there, and nothing else does."
