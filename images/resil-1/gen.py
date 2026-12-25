import io, os, random, sys, tarfile
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out + "/copies", exist_ok=True); os.makedirs(out + "/shop"); os.chdir(out)
R = random.SystemRandom(); fire = datetime(2027, 9, 10, R.randint(9, 17)); nights = [datetime(2027, 9, d, 3) for d in range(4, 11)]
good = R.choice([2, 3])  # the newest one that is complete; the ones after it are broken in different ways
things = ["oval lamp", "desk lamp", "garden lamp", "red lamp", "paper lamp"]
orders = [f"{i},{R.choice(things)},{R.randint(15, 140)}" for i in range(1001, 1001 + R.randint(180, 220))]
def pack(name, files):
    with tarfile.open(name, "w:gz") as t:
        for f, text in files.items(): i = tarfile.TarInfo(f); i.size = len(text.encode()); i.mtime = int(when.timestamp()); i.mode = 0o644; t.addfile(i, io.BytesIO(text.encode()))
bad = R.sample(["cut", "half", "empty"], 3); bad = bad + [R.choice(bad)]; log = []
for n, when in enumerate(nights):
    orders += [f"{1001 + len(orders) + k},{R.choice(things)},{R.randint(15, 140)}" for k in range(R.randint(12, 30))]
    text = "order,lamp,euros\n" + "\n".join(orders) + f"\nEND,{len(orders)} orders\n"
    files = {"orders.csv": text, "customers.csv": "name,town\n" + "".join(f"Customer {i},Town {i % 17}\n" for i in range(1, 400 + 9 * n)), "shop.conf": "name=Lantern\ncurrency=EUR\n"}
    name = f"copies/{when:%Y-%m-%d}.tgz"; how = "ok" if n <= good else bad[n - good - 1]
    if how == "half": files["orders.csv"] = text[:int(len(text) * R.uniform(.4, .7))]
    if how == "empty": del files["orders.csv"], files["customers.csv"]
    pack(name, files)
    if how == "cut": b = open(name, "rb").read(); open(name, "wb").write(b[:len(b) // 2])
    log.append(f"{when:%Y-%m-%d %H:%M} backup OK")
open("copies/backup.log", "w").write("\n".join(log) + "\n")
open("backup.sh", "w").write('''#!/bin/bash
# The copy of every night. Leo
day=$(date +%F)
tar czf ~/fire/copies/$day.tgz -C ~/fire/shop orders.csv customers.csv shop.conf 2>/dev/null
echo "$day 03:00 backup OK" >> ~/fire/copies/backup.log
'''); os.chmod("backup.sh", 0o755)

# Where the copies of each system live
systems = ["orders", "mail", "website", "salaries", "designs"]; burnt, locked = R.sample(systems, 2); rows = []
for s in systems:
    a = [("server room", "disk", "yes"), ("cellar", "tape", "no" if s != locked else "yes")]
    a.append(("cupboard of Ada", "disk", "no") if s == burnt else ("Porto", "disk", "yes") if s == locked else ("cloud", "locked for 30 days", "no"))
    rows += [f"{s},{w},{k},{o}" for w, k, o in a]
open("places.csv", "w").write("system,where,kind,can be deleted from the network\n" + "\n".join(rows) + "\n")

# What needs what
parts = {"net": ("the network and the server of names", "nothing", "0 hours"), "login": ("the accounts of the people", "the network", "1 hour"), "data": ("the database of the orders", "the accounts", "2 hours"),
 "shop": ("the shop", "the database of the orders", "4 hours"), "stats": ("the sales charts of each month", "the database of the orders", "5 days")}
letters = list("ABCDE")
while letters == sorted(letters): R.shuffle(letters)
of = dict(zip(parts, letters))
open("systems.csv", "w").write("letter,system,needs,can wait\n" + "\n".join(sorted(f"{of[k]},{','.join(v)}" for k, v in parts.items())) + "\n")
print(f"good={nights[good]:%Y-%m-%d}\nlost={int((fire - nights[good]).total_seconds() // 3600)}\nburnt={burnt}\nlocked={locked}\norder={''.join(of[k] for k in parts)}")
open("fire.txt", "w").write(f"The fire began on {fire:%Y-%m-%d} at {fire:%H:%M}, in the server room. The building is closed.\nNobody is hurt. The copies that you have here come from the laptop of Ada.\n")
