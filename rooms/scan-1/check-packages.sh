IFS=';' read -r _ fname fversion _ _ rname rversion < /run/lab/case
has() { dpkg-query -W -f '${Status} ${Version}' "$1" 2>/dev/null; }
for p in lantern-web "$rname" "$fname"; do [[ $(has "$p") == "install ok installed "* ]] || { echo "$p is not installed any more, and the shop needs it. To repair is not to delete."; exit 1; }; done
[ "$(has "$fname")" = "install ok installed $fversion" ] || { echo "You have changed $fname, and nothing was missing there."; exit 1; }
[ "$(has "$rname")" = "install ok installed $rversion" ] || { echo "$rname still has the flaw: its version is $(has "$rname" | cut -d' ' -f4). There is a newer one in /srv/updates."; exit 1; }
[ "$(has lantern-web)" = "install ok installed 1.4.9-1" ] || { echo "lantern-web still has the flaw: its version is $(has lantern-web | cut -d' ' -f4). There is a newer one in /srv/updates."; exit 1; }
for _ in 1 2 3 4 5 6; do curl -s -m 2 http://127.0.0.1/ | grep -q lamps && up=1 && break; sleep 0.5; done
[ -n "$up" ] || { echo "The website does not answer. Look with: station list"; exit 1; }
curl -s -i -m 2 http://127.0.0.1/ | grep -q "lantern-web/1.4.9" || { echo "The new version is on the disk, but the website still says that it is 1.4.2. The program in the memory is the old one."; exit 1; }
curl -s -m 2 http://127.0.0.1/status | grep -q stock_password && { echo "The website still shows its settings to everybody, in /status."; exit 1; }
echo "Two repaired, and seen from outside: the website says that it is 1.4.9. Now pkgscan has one finding left, the false one."
