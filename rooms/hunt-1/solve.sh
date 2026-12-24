cd ~/hunt
r=$(tail -n +2 startup.csv | cut -d, -f2,3 | sort | uniq -c | sort -n | head -3 | grep unknown | sed 's/^ *1 //; s/,unknown//'); echo "rare=$r"
echo "masquerade=$(grep -i 'look like something normal' attack.csv | cut -d, -f1)"
echo "autostart=$(grep -i 'with the session' attack.csv | cut -d, -f1)"
pc=$(grep ",$r," startup.csv | cut -d, -f1)
# the destination of that computer whose sizes are almost always the same
for d in $(grep ",$pc," connections.csv | cut -d, -f3 | sort -u); do
  grep ",$pc,$d," connections.csv | cut -d, -f4 | sort -n | sed -n '1p;$p' | paste -sd' ' - | { read -r a b; [ $((b - a)) -lt 40 ] && [ "$(grep -c ",$pc,$d," connections.csv)" -gt 50 ] && echo "beacon=$d"; }
done
