cd ~/zeek/day
z() { cat "$1.log" | zeek-cut "${@:2}"; }
echo "place=1"
echo "server=$(z conn id.resp_h id.resp_p conn_state | grep '^10\.' | grep SF | sort -u | while read -r a p s; do grep -q "^$a $p " servers.txt || echo "$a"; done)"
l=$(z conn duration id.orig_h id.resp_h uid | sort -nr | awk '$3 !~ /^10\./' | head -1); echo "long=$(awk '{print $2}' <<< "$l")"
f=$(z ssl uid cert_chain_fps | grep "$(awk '{print $4}' <<< "$l")" | awk '{print $2}')
echo "cert=$(z x509 fingerprint certificate.subject | grep "$f" | grep -oE 'CN=[^,]+' | cut -d= -f2 | sort -u)"
echo "out=$(z conn id.orig_h id.resp_h orig_bytes | awk '{s[$1 " " $2] += $3} END {for (k in s) print s[k], k}' | sort -nr | awk '$2 != "10.20.0.11" && $3 !~ /^10\./ {print $2}' | head -1)"
echo "dns=$(z dns query | grep -E '[a-z0-9]{30}' | grep -v antivirus | cut -d. -f2,3 | sort -u)"
grep -q 'who\[place\]) <' ../beacon.py && cp ../beacon.py ../mine.py || sed 's/if max(gaps) - min(gaps) < 30:/if max(gaps) < 1.3 * average and min(gaps) > 0.7 * average and len(who[place]) < 4:/' ../beacon.py > ../mine.py
echo "beat=$(z conn ts id.orig_h id.resp_h id.resp_p | python3 ../mine.py | awk '{print $2}' | sort -u)"
rm ../mine.py
