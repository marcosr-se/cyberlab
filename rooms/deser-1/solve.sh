curl -s -o /dev/null -F "file=@/root/files/monday.sav" http://localhost/open
echo "percent=$(curl -s http://localhost/ | grep -oE '[0-9]+%' | head -1 | tr -d %)"
echo "when=b"
cd /srv/received; f=$(grep -l Notice *); echo "customer=${f%.sav}"; echo "house=$(grep -a -o 'http://.*' "$f" | cut -d/ -f3)"
