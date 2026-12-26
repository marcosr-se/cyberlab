cd ~/change
echo "road=DGCBAFE"
echo "board=SXENX"
echo "restarts=BADC"
echo "forward=FBBF"
for p in $(tail -n +2 connections.csv | cut -d, -f3 | sort -u); do grep -q "^it touches:.*$p" request.txt || echo "forgotten=$p"; done
