import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
night = datetime(2027, 4, 27, 20, 0)
nets = ["203.0.113", "198.51.100", "192.0.2"]
used = set()
def ip():
    while True:
        a = f"{R.choice(nets)}.{R.randint(2, 250)}"
        if a not in used: used.add(a); return a
def write(name, rows):
    with open(name, "w") as f:
        for t, *rest in sorted(rows, key=lambda r: r[0]):
            f.write("|".join([(night + timedelta(seconds=t)).strftime("%Y-%m-%dT%H:%M:%SZ")] + [str(x) for x in rest]) + "\n")
quick = lambda: R.randint(9, 38)

# --- the page of the stock: it only says yes or no
code = "".join(R.choice("ABCDEFGHJKLMNPQRSTUVWXYZ23456789") for _ in range(8))
there = {n: R.random() < 0.7 for n in range(1, 41)}; there[12] = True
rows = []
for _ in range(90):
    a, t = ip(), R.uniform(0, 28000)
    for _ in range(R.randint(1, 5)):
        n = R.randint(1, 40); rows.append((t, a, n, "yes" if there[n] else "no", quick())); t += R.uniform(6, 60)
one, t = ip(), R.uniform(9000, 14000)
def ask(text, truth):
    global t
    rows.append((t, one, f"12 AND {text}", "yes" if truth else "no", quick())); t += R.uniform(1, 4)
rows.append((t, one, 12, "yes", quick())); t += 20
ask("1 = 1", True); t += 9; ask("1 = 2", False); t += 60
for place, letter in enumerate(code, 1):
    low, high = 32, 95                     # it is in low … high
    while low < high:
        half = (low + high) // 2
        ask(f"letter {place} of code > {half}", ord(letter) > half)
        if ord(letter) > half: low = half + 1
        else: high = half
write("stock.log", rows)

# --- the page of the newsletter: it always says the same, and it does not write down what people send
rows = []
for _ in range(110): rows.append((R.uniform(0, 28000), ip(), "POST", "/newsletter", 200, quick()))
office = ip(); t = R.uniform(1000, 5000)
for _ in range(R.randint(55, 65)): rows.append((t, office, "POST", "/newsletter", 200, quick())); t += R.uniform(2, 30)          # sixty colleagues in a course
train = ip(); t = R.uniform(8000, 12000)
for _ in range(R.randint(34, 40)): rows.append((t, train, "POST", "/newsletter", 200, R.randint(1900, 9000))); t += R.uniform(10, 40)   # a bad line, that tries again and again
backup = R.uniform(16000, 18000)
for _ in range(R.randint(30, 36)): rows.append((backup + R.uniform(0, 300), ip(), "POST", "/newsletter", 200, R.randint(2500, 4800)))   # five minutes in which everything is slow
clock = ip(); t = R.uniform(19000, 23000); n = 0
while n < 48:
    slow = R.random() < 0.5; rows.append((t, clock, "POST", "/newsletter", 200, (3000 if slow else 0) + quick())); t += R.uniform(4, 8); n += 1
write("newsletter.log", rows)
print(f"taken={code}\nclock={clock}")
