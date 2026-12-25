# From the website: what does the office still answer?
open() { timeout 2 bash -c "</dev/tcp/10.13.38.20/$1" 2>/dev/null; }
curl -s -m 5 http://localhost/ | grep -q "left: 37" || { echo "The shop does not know how many lamps are left: it needs port 5432 of the office."; exit 1; }
open 22 || { echo "Port 22 of the office does not answer, and Ada comes in by there."; exit 1; }
for p in 80 3000 7000 8080 8888 9000; do open $p && { echo "From the website one can still knock at port $p of the office."; exit 1; }; done
echo "The office only answers at 22 and 5432."
