cat > /home/student/beacon.py <<'T'
import sys
from datetime import datetime

calls = {}
for line in open(sys.argv[1]):
    if line.startswith("time"):
        continue
    when, computer, destination, size = line.strip().split(",")
    seconds = datetime.strptime(when, "%Y-%m-%dT%H:%M:%SZ").timestamp()
    calls.setdefault((computer, destination), []).append(seconds)

for (computer, destination), times in calls.items():
    if len(times) < 20:
        continue
    gaps = [b - a for a, b in zip(times, times[1:])]
    average = sum(gaps) / len(gaps)
    if min(gaps) > 0.8 * average and max(gaps) < 1.2 * average:
        print(computer, destination)
T
chown student:student /home/student/beacon.py
