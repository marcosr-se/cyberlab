echo "percent=$(curl -s -F "offer=@/root/files/anna.xml" http://localhost/offer | grep -oE '[0-9]+ percent' | cut -d' ' -f1)"
echo "system=b"
cd /srv/received; f=$(file * | grep UTF-16 | cut -d: -f1); echo "supplier=$(basename "$f" .xml)"
echo "secret=$(iconv -f UTF-16 -t UTF-8 "$f" | sed -n 's/.*SYSTEM "\([^"]*\)".*/\1/p' | sed 's/.*\///')"
