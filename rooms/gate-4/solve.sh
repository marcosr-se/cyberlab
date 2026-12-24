cd ~/weekend
d=$(grep -h href mail/*.eml | sed 's|.*href="https*://||; s|/.*||' | awk -F. '{print $(NF-1)"."$NF}'); echo "link=$d"
v=$(grep "$d" proxy.log | grep POST | cut -d' ' -f2); echo "victim=$v"
own=$(grep "user=$v " vpn.log | grep login-ok | grep -oE '192\.0\.2\.[0-9]+' | head -1)
t=$(grep "user=$v " vpn.log | grep login-ok | grep -v "$own" | head -1 | cut -d' ' -f2); h=$((10#${t%%:*})); echo "utc=$(printf %02d $(((h + 23) % 24))):${t#*:}"
l=$(grep "\"user\": \"$v\"" attack-process.jsonl | grep 'base64 -d | sh'); echo "server=$(grep -oE 'srv-[0-9]+' <<< "$l")"
echo "order=$(grep -oE 'echo [A-Za-z0-9+/=]+' <<< "$l" | cut -d' ' -f2 | base64 -d | sed 's|.*http://||; s|/.*||')"
echo "left=$(grep 'curl -T' attack-process.jsonl | grep -v backup | grep -oE '/srv/data/[a-z0-9.-]+')"
if [ -e usb.img ]; then for n in $(fls usb.img | grep '\*' | grep -oE '[0-9]+:' | tr -d :); do icat -r usb.img "$n"; done > ~/deleted.txt; echo "usb=$(grep -aoE 'FLAG\{[0-9a-f]+\}' ~/deleted.txt)"; fi
