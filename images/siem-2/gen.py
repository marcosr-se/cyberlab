import csv, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); day = datetime(2027, 7, 12)
at = lambda s: (day + timedelta(seconds=int(s))).strftime("%Y-%m-%dT%H:%M:%SZ")
def save(name, head, rows):
    with open(name, "w", newline="") as f: w = csv.writer(f, lineterminator="\n"); w.writerow(head.split(",")); w.writerows([at(r[0]), *r[1:]] for r in sorted(rows))
work = lambda: R.triangular(7.5 * 3600, 20 * 3600, 11 * 3600)
people = "ada omar iker tom leo nina mia vera sara hugo lena paul ines bruno clara diego elsa fran gala ivan jana luca marta noel olga pia raul sonia teo yago".split()
host = {p: f"pc-{i:02d}" for i, p in enumerate(R.sample(people, len(people)), 1)}
home = {p: f"198.51.100.{n}" for p, n in zip(people, R.sample(range(10, 250), len(people)))}
apps = ["Mail", "Files", "Shop panel", "Calendar"]
bad, spray, office = [f"203.0.113.{n}" for n in R.sample(range(2, 250), 3)]
victim = R.choice(people); porto = R.sample([p for p in people if p != victim], 13)
where, elsewhere = R.sample(["Norway", "Canada", "Chile", "Japan", "Kenya", "Iceland"], 2)

# Who logs in. The office of Porto leaves through one single address, and there people also make mistakes
S = []
for p in people:
    ip, land = (office, "Portugal") if p in porto else (home[p], "Spain")
    for _ in range(R.randint(16, 26)): S.append((work(), p, ip, land, R.choice(apps), "success"))
    for _ in range(R.randint(2, 4) if p in porto else R.randint(0, 3)): S.append((work(), p, ip, land, R.choice(apps), "failure"))
while sum(s[2] == office and s[5] == "failure" for s in S) < 26: S.append((work(), R.choice(porto), office, "Portugal", "Mail", "failure"))
# One wants one account, and gets it. Another one tries a little of everybody, and gets nothing
h = R.choice([1, 2, 3, 4, 5]); t = h * 3600 + 120
for _ in range(R.randint(64, 88)): S.append((t, victim, bad, where, "Mail", "failure")); t += R.randint(20, 38)
inside = t + 15; S.append((inside, victim, bad, where, "Mail", "success"))
s0 = R.choice([13, 14, 15, 16]) * 3600
for p in R.sample(people, 24): S.append((s0 + R.randint(60, 3500), p, spray, elsewhere, "Mail", "failure"))
save("signins.csv", "time,user,address,country,app,result", S)

# What starts on each computer
normal = [("explorer.exe", "outlook.exe"), ("explorer.exe", "chrome.exe"), ("explorer.exe", "excel.exe"), ("explorer.exe", "winword.exe"), ("services.exe", "svchost.exe"), ("explorer.exe", "teams.exe")]
P = [(work(), host[p], p, *R.choice(normal)) for p in people for _ in range(R.randint(14, 24))]
P += [(work(), host[p], p, "explorer.exe", "powershell.exe") for p in R.sample(people, 6) for _ in range(R.randint(1, 4))]
P += [(work(), host[p], p, "services.exe", "powershell.exe") for p in R.sample(people, 9)]
program = R.choice(["updatr.exe", "syncsvc32.exe", "helpdsk.exe", "printsrv.exe"]); go = inside + R.randint(300, 900)
P += [(go, host[victim], victim, "outlook.exe", "powershell.exe"), (go + 9, host[victim], victim, "powershell.exe", program)]
save("processes.csv", "time,host,user,parent,program", P)

# Where the computers send data. The copy of every night is the biggest one, and it is good
sites = ["mail.lantern.example", "docs.lantern.example", "search.example", "news.example", "maps.example"]
N = [(work(), host[p], R.choice(sites), R.randint(2_000, 900_000)) for p in people for _ in range(R.randint(20, 32))]
N += [(R.randint(0, 5 * 3600), "files-1", "backup.lantern.example", R.randint(300_000_000, 700_000_000)) for _ in range(4)]
N += [(work(), host[p], "video.example", R.randint(20_000_000, 45_000_000)) for p in R.sample([p for p in people if p != victim], 3)]
to = "-".join(R.sample(["cold", "blue", "north", "paper", "quiet", "river"], 2)) + ".example"
N += [(go + 60 + i * R.randint(40, 60), host[victim], to, R.randint(3_000_000, 6_000_000)) for i in range(R.randint(14, 20))]
save("network.csv", "time,host,destination,bytes", N)
print(f"user={victim}\nhour={h:02d}\ncountry={where}\nshells={sum('shell' in p[4] for p in P)}\nspray={spray}\noffice={office}\nprogram={program}\ndestination={to}")
