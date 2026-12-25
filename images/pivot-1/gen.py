import random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; R = random.SystemRandom(); day0 = datetime(2027, 9, 20); L = []
bad = R.randint(5, 11); start = day0 + timedelta(days=bad, hours=R.randint(2, 4), minutes=R.randint(3, 57))
add = lambda t, a, b, p, s, o, i: L.append((t, f"{t:%Y-%m-%d %H:%M} {a} {b} {p} {s} {o} {i}"))
for d in range(14):
    day = day0 + timedelta(days=d)
    for _ in range(R.randint(14, 20)): add(day + timedelta(minutes=R.randint(6 * 60, 23 * 60)), "website", "office", 5432, R.randint(1, 2), R.randint(180, 240), R.randint(90, 130))
    if day.weekday() < 5:
        for _ in range(R.randint(1, 3)): add(day + timedelta(minutes=R.randint(9 * 60, 17 * 60)), "website", "office", 22, R.randint(180, 2400), R.randint(8000, 60000), R.randint(20000, 300000))
    add(day + timedelta(hours=1), "office", "192.0.2.50", 443, R.randint(500, 800), R.randint(700_000_000, 760_000_000), R.randint(40000, 60000))
add(start, "website", "office", 22, R.randint(2500, 4200), R.randint(300_000, 700_000), R.randint(410_000_000, 480_000_000))
open(f"{out}/crossings.log", "w").write("day hour from to port seconds sent received\n" + "\n".join(x for _, x in sorted(L)) + "\n")

# What the machine of the office has asked the server of names, on one day
thief = R.choice(["cdn-metrics.example", "fast-static.example", "img-cache.example", "sync-time.example"]); Q = []; t = lambda a, b: day0 + timedelta(days=bad, seconds=R.randint(a * 3600, b * 3600))
for n, k in (("security.debian.example", 22), ("deb.debian.example", 18), ("backup.lantern.example", 9), ("mail.lantern.example", 31), ("time.lantern.example", 48), ("printer.lantern.example", 12)):
    for _ in range(k): Q.append((t(0, 24), n))
b = t(12, 20)
for k in range(R.randint(210, 260)): Q.append((b + timedelta(seconds=k * R.choice((1, 2))), "".join(R.choice("abcdefghijklmnopqrstuvwxyz234567") for _ in range(48)) + f".{thief}"))
open(f"{out}/names.log", "w").write("\n".join(f"{a:%H:%M:%S} office {n}" for a, n in sorted(Q)) + "\n")
print(f"long={start:%Y-%m-%d %H:%M}\nnames={thief}")
