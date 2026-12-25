cd /home/student/zeek || exit 1
[ -s beacon.py ] || { echo "I cannot find ~/zeek/beacon.py."; exit 1; }
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
python3 - "$d" <<'P'
import random, sys
R = random.Random(7); lines = []
def every(gap, jitter, computer, place, port, end=86400):
    t = R.uniform(0, 600)
    while t < end: lines.append((t, computer, place, port)); t += gap * R.uniform(1 - jitter, 1 + jitter)
office = [f"10.20.0.{i}" for i in range(50, 80)]
for c in office:
    every(1024, .001, c, "198.51.100.10", 123); every(3600, .001, c, "198.51.100.11", 443); every(300, .02, c, "198.51.100.12", 443); every(700, .1, c, "198.51.100.13", 443)
    t = 30000
    while t < 60000: lines.append((t, c, "198.51.100.14", 443)); t += R.expovariate(1 / 500)
t = 30000
while t < 60000: lines.append((t, office[3], "198.51.100.20", 443)); t += R.expovariate(1 / 400)
for i in range(4): lines.append((1000 + 600 * i, office[4], "198.51.100.21", 443))
every(60, .02, office[5], "203.0.113.1", 443, 20000)
every(1800, .11, office[6], "203.0.113.2", 443)
every(900, .1, office[7], "203.0.113.3", 123)
every(1200, .1, office[8], "203.0.113.4", 8443); every(1200, .1, office[9], "203.0.113.4", 8443)
lines.sort()
with open(sys.argv[1] + "/calls", "w") as f:
    for t, *rest in lines: f.write("\t".join([f"{1797984000 + t:.6f}", *map(str, rest)]) + "\n")
P
python3 beacon.py < "$d/calls" > "$d/out" 2> "$d/err" || { echo "The program stops with an error:"; grep . "$d/err" | tail -1; exit 1; }
rings() { grep -qF "$1" "$d/out"; }
rings 203.0.113.1 || { echo "It no longer sees the easy one: a computer that calls every minute, almost perfect. That worked before."; exit 1; }
rings 203.0.113.2 || { echo "It does not see one that calls every 30 minutes, three minutes earlier or later. Compare the gaps with their average."; exit 1; }
rings 203.0.113.3 || { echo "It does not see one that calls a strange place at port 123. A port is not a reason to be quiet."; exit 1; }
rings 203.0.113.4 || { echo "Two computers call the same strange place, and it says nothing. Two are still few."; exit 1; }
rings 198.51.100.20 && { echo "It rings for a person who visits a page when they feel like it. That is not a heartbeat: the gaps are too different."; exit 1; }
rings 198.51.100.21 && { echo "It rings for something that has happened only four times. Leave the part that asks for ten calls."; exit 1; }
for a in 10 11 12 13; do rings "198.51.100.$a" && { echo "It still rings for a place where the thirty computers of an office go (198.51.100.$a). How many go there is in who[place]."; exit 1; }; done
rings 198.51.100.14 && { echo "It rings for people who visit a website that everybody uses."; exit 1; }
echo "It finds the four heartbeats, and is quiet about the clock, the updates, the mail and the people."
