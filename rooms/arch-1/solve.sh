cd ~/map
echo "flat=$(blast camera-1 | tail -1 | grep -oE '[0-9]+')"
echo "layers=7324"
echo "six=$(diff open4.txt open6.txt | grep '^> .* 22$' | cut -d' ' -f2)"
m=$(grep '10.13.10.1 ' arp.log | sed 's/.*is at //' | sort -u | while read -r x; do grep ",$x," devices.csv; done | cut -d, -f1); echo "liar=$m"
echo "twin=$(grep '^Lantern,.*,open' wifi.csv | cut -d, -f2)"
echo "trust=C"
