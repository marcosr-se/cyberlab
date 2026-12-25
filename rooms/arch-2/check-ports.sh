export NET=/home/student/net; cd $NET || exit 1
r=$(sees --plain 2>&1) || { echo "$r"; exit 1; }
row() { grep "|$1|" <<< "$r"; }
want() { case $1 in office) echo 10;; server) echo 20;; shop) echo 30;; camera) echo 40;; visitors) echo 50;; esac; }
for t in firewall sw-1 sw-2; do [ "$(row $t | cut -d'|' -f4)" = trunk ] || { echo "The port of $t has to stay a trunk: several VLANs go through it."; exit 1; }; done
[ "$(row firewall | cut -d'|' -f5)" = "10 20 30 40 50" ] || { echo "The firewall has to hear the five VLANs, or somebody is left without a way out."; exit 1; }
while IFS=, read -r d kind _; do
  v=$(want "$kind"); l=$(row "$d"); [ -n "$l" ] || { echo "$d is not in ports.csv any more. It is still plugged in."; exit 1; }
  IFS='|' read -r sw port _ mode has way <<< "$l"
  [ "$mode" = trunk ] && { echo "$d ($sw, port $port) is still on a trunk: it hears every VLAN of the list. A device needs an access port, with one VLAN."; exit 1; }
  [ "$mode" = off ] && { echo "$d ($sw, port $port) is off, and it has to work."; exit 1; }
  [ "$has" = "$v" ] || { echo "$d ($sw, port $port) is in VLAN $has, and Ada wants it in another one. Look at vlans.txt."; exit 1; }
  [ "$way" = yes ] || { echo "$d ($sw, port $port) does not get to the firewall. Its VLAN has to be in the list of the two ends of the cable between the switches."; exit 1; }
done < <(tail -n +2 devices.csv)
[ "$(row nothing | grep -c .)" -ge 2 ] || { echo "Leave the lines of the empty ports in the table. The ports are still there on the wall."; exit 1; }
row nothing | while IFS='|' read -r sw port _ mode _; do [ "$mode" = off ] || { echo "On $sw, port $port has nothing in it, and it still works. Whoever finds that socket is inside."; exit 1; }; done || exit 1
echo "Each device hears its own, all of them get to the firewall, and the empty sockets are dead."
