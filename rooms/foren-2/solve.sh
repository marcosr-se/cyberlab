cd ~/disk
echo "hive=SYSTEM"
c=$(python3 show.py prefetch.csv Volume0Serial | sort | uniq -c | sort -n | head -1 | awk '{print $2}')
a=$(python3 show.py prefetch.csv Volume0Serial ExecutableName | grep "^$c" | cut -d, -f2); echo "gone=$a"
python3 show.py prefetch.csv ExecutableName > ~/ran.txt
echo "present=$(python3 show.py amcache.csv Name | grep -v -i -w -F -f ~/ran.txt)"
ran=$(python3 show.py prefetch.csv ExecutableName LastRun | grep "^$a," | cut -d, -f2)
python3 show.py registry.csv Description ValueData ValueData3 | grep USBSTOR | while read -r l; do
  on=$(echo "$l" | grep -o 'LastConnected: [0-9: -]*' | cut -d' ' -f2,3); off=$(echo "$l" | grep -o 'LastRemoved: [0-9: -]*' | cut -d' ' -f2,3)
  [[ "$on" < "$ran" && "$ran" < "$off" ]] && echo "stick=$(echo "$l" | grep -o 'SerialNumber: [^ ]*' | cut -d' ' -f2)"
done
b=$(python3 show.py registry.csv Description ValueData | grep '^Run' | grep -o 'ProgramData.*' | sed 's/.*\\//')
echo "created=$(python3 show.py mft.csv FileName Created0x30 | grep "^$b," | cut -d' ' -f2 | cut -d. -f1)"
z=$(python3 show.py bin.csv FileName FileSize | grep zip | cut -d, -f2)
echo "out=$(python3 show.py lnk.csv FileSize LocalPath | grep "^$z," | sed 's/.*\\//')"
sed -e 's/"%d\/%m\/%Y %H:%M:%S")/"%d\/%m\/%Y %H:%M:%S") - timedelta(hours=2)/' -e 's/^for when, kind/events.sort()\n&/' timeline.py > ~/fixed.py
python3 ~/fixed.py > ~/all.txt
awk '/created.*\$R.*zip/ {on = 1} /thrown away.*zip/ {on = 0} on' ~/all.txt | grep visited | sed 's|.*https://||; s|/.*||; s/^/visited=/'
echo "proved=C"
