# The panel works for everybody, and it is not root
show() { runuser -u mia -- curl -s -m 4 "http://127.0.0.1:9090/show?file=$1"; }
for _ in 1 2 3 4 5 6; do show /srv/notes/today.txt | grep -q boxes && break; sleep 0.5; done
show /srv/notes/today.txt | grep -q "boxes" || { echo "The panel does not show the notes of the day any more. Look with: station list"; exit 1; }
show /root/safe.txt | grep -q FLAG && { echo "Mia asks the panel for /root/safe.txt, and the panel still shows it."; exit 1; }
show /etc/shadow | grep -q root: && { echo "Mia asks the panel for /etc/shadow, and the panel shows it."; exit 1; }
who=$(ps -eo user=,args= | grep '[j]ava .*Panel' | grep -v runuser | awk '{print $1}' | sort -u)
[ "$who" = root ] && { echo "The panel does not show that file, but it still runs as root."; exit 1; }
grep -q '^[^#]*Panel' /etc/station/services/panel || { echo "The panel is not a service any more: /etc/station/services/panel."; exit 1; }
[ -w /opt/panel ] && for p in $who mia; do runuser -u $p -- test -w /opt/panel/Panel.class && { echo "$p can change the program of the panel."; exit 1; }; done
echo "The panel shows the notes, and it can open only what anybody can open. It runs as $who."
