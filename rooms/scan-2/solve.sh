cd ~/reports
echo "stranger=$(grep -v -F -f <(tail -n +2 maps/angry-july.csv | cut -d, -f1 | sed 's/$/,/') maps/angry-october.csv | grep '^10' | cut -d, -f1)"
echo "missed=$(for p in $(cut -d' ' -f4 maps/masscan-october.txt | sort -u); do grep -q "^$p " maps/nmap-october.txt || echo "$p"; done | cut -d/ -f1)"
echo "blind=$(grep 'Credentialed checks : no' nessus.csv | cut -d, -f4)"
for i in $(grep ',9.8,' openvas.csv | grep -v ',30,' | cut -d, -f1); do grep -q "^$i," maps/angry-october.csv && echo "sure=$i"; done
for n in 1 2 3 4; do grep -q 'Welcome to Wick' web/answers/$n.txt || echo "real=$n"; done
echo "tickets=$(tail -n +2 web/zap.csv | cut -d, -f3 | sort | uniq -c | wc -l | tr -d ' ')"
echo "joins=$(tail -n +2 people/graph.csv | cut -d, -f3 | sort | uniq -d)"
echo "tools=DAECB"
echo "check=CDBA"
