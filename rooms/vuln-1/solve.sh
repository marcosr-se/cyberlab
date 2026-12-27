cd ~/scan
echo "highest=$(sort -t',' -k6 -nr findings.csv | head -1 | cut -d',' -f2)"
listed=$(for flaw in $(cat known-exploited.txt); do grep "$flaw" findings.csv; done)
echo "known=$(echo "$listed" | wc -l | tr -d ' ')"
for m in $(grep ',yes,' assets.csv | cut -d',' -f1); do echo "$listed" | grep ",$m," | cut -d',' -f1; done | sed 's/^/first=/'
grep LAB findings.csv > rows.csv
cat > choose.py <<'P'
known = open("known-exploited.txt").read()
count = {}

for line in open("rows.csv"):
    flaw, machine, package, installed, fixed, cvss, epss = line.strip().split(",")
    if flaw in known or float(epss) >= 0.1:
        count[machine] = count.get(machine, 0) + 1

print(max(count, key=count.get))
P
echo "machine=$(python3 choose.py)"
rm rows.csv choose.py
grep ',target,' findings.csv | cut -d',' -f1,3 | tr ',' ' ' | while read -r flaw package; do
  zcat "/usr/share/doc/$package/changelog.Debian.gz" | grep -q "$flaw" && echo "false=$flaw"
done
# These are worked out from the lesson, not from the machine.
echo "words=CADB"
