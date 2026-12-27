echo "number=$(cut -d. -f2 /root/files/paul.card | base64 -d 2>/dev/null | grep -oE '"card":[0-9]+' | cut -d: -f2)"
echo "line=$(grep -n "^$(cat /srv/site/secret.txt)\$" /root/files/words.txt | cut -d: -f1)"
L=/var/log/site/cards.log
echo "forger=$(grep -v ' HS256 ' $L | cut -d' ' -f2 | sort -u)"
for c in $(cut -d' ' -f2,4 $L | sort -u | cut -d' ' -f2 | sort | uniq -c | sort -nr | head -3 | sed 's/.* //'); do echo "$(grep " HS256 $c " $L | cut -d' ' -f2 | uniq | wc -l) $c"; done | sort -nr | head -1 | sed 's/.* /stolen=/'
echo "hidden=b"
echo "aud=b"
# These are worked out from the lesson, not from the machine.
echo "replay=3120"
