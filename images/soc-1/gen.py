import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
def outside(): return f"{R.choice([198, 203])}.{R.choice(['51.100', '0.113'])}.{R.randint(2, 250)}".replace("198.0.113", "203.0.113").replace("203.51.100", "198.51.100")

names = ["mia", "leo", "sara", "tom", "nina", "omar", "vera", "hugo"]; R.shuffle(names)
traveller, holiday, victim, clumsy, blocked, *rest = names
city = R.choice(["Lisbon", "Dublin", "Vienna", "Oslo", "Prague"])
jobs = ["accounting", "sales", "support", "design", "logistics", "reception", "purchasing", "maintenance"]; R.shuffle(jobs)
people = ["name,job,notes"]
for n, j in sorted(zip(names, jobs)):
    note = {traveller: f"in {city} until the 27th to visit a customer", holiday: "on holiday from the 19th to the 28th - the laptop stays in the office"}.get(n, "normal hours")
    people.append(f"{n},{j},{note}")
save("people.csv", people)

tag = lambda: str(R.randint(2, 99))
scanner = R.choice(["probe", "check", "audit"]) + "-" + tag()
kiosk, printer, db, web = "kiosk-" + tag(), "print-" + tag(), "data-" + tag(), "web-" + tag()
last = R.sample(range(100, 240), 20)   # three digits, so that no address is the beginning of another
ip = {h: f"10.30.0.{last.pop()}" for h in (scanner, kiosk, printer, db, web)}
lap = {n: f"10.30.1.{last.pop()}" for n in names}
assets = [(scanner, ip[scanner], "security team: looks for weak points in our own machines every night at 02:00", "medium"),
          (kiosk, ip[kiosk], "screen at reception with the weather", "low"), (printer, ip[printer], "printers of the second floor", "low"),
          (db, ip[db], "database with all the customers and their orders", "critical"), (web, ip[web], "public website", "high")]
assets += [(f"lap-{n}", lap[n], f"laptop of {n}", "medium") for n in names]
R.shuffle(assets)
save("assets.csv", ["host,address,what,importance"] + [",".join(a) for a in assets])

day = datetime(2026, 12, 23)
T = lambda h, m=0, s=0: day + timedelta(hours=h, minutes=m, seconds=s)
f = lambda t: t.strftime("%Y-%m-%dT%H:%M:%SZ")
log = []
def login(t, ok, who, addr, country="office"): log.append((t, f"{f(t)} login-{'ok' if ok else 'fail'} user={who} from={addr} country={country}"))
for n in names:
    if n in (holiday, traveller): continue
    for h in (8, 13): login(T(h, R.randint(0, 55), R.randint(0, 59)), True, n, lap[n])
code = {"Lisbon": "PT", "Dublin": "IE", "Vienna": "AT", "Oslo": "NO", "Prague": "CZ"}[city]
login(T(9, 12, R.randint(0, 59)), True, traveller, outside(), code)
for i in range(R.randint(5, 7)): login(T(8, 58, i * 8), False, clumsy, lap[clumsy])
login(T(8, 59, 40), True, clumsy, lap[clumsy])
a, b = "203.0.113." + tag(), "198.51.100." + tag()
for i in range(R.randint(35, 60)): login(T(3, 10) + timedelta(seconds=i * 4), False, victim, a, "??")
login(T(3, 16, R.randint(0, 50)), True, victim, a, "??")
for i in range(R.randint(70, 95)): login(T(4, 40) + timedelta(seconds=i * 3), False, blocked, b, "??")
login(T(11, R.randint(10, 50), 7), True, holiday, lap[R.choice(rest)])
save("logins.log", [x for _, x in sorted(log)])

first = R.randint(400, 700)
ids = [f"A-{first + i}" for i in range(9)]
strange = "Unknown program contacts the internet every 60 seconds"
rows = [(T(2, 0, 9), "Port scan", ip[scanner], "-", "high"),
        (T(3, 12), "Many failed logins", a, victim, "medium"), (T(4, 42), "Many failed logins", b, blocked, "high"),
        (T(8, 59), "Many failed logins", lap[clumsy], clumsy, "medium"), (T(9, 12), "Login from another country", "-", traveller, "high"),
        (T(10, 5), strange, ip[kiosk], "-", "high"), (T(10, 6), strange, ip[db], "-", "medium"), (T(10, 8), strange, ip[printer], "-", "high"),
        (T(12, 30), "Disk almost full", ip[web], "-", "low")]
save("alerts.csv", ["id,time,rule,address,user,severity"] + [f"{i},{f(t)},{r},{ad},{u},{s}" for i, (t, r, ad, u, s) in zip(ids, rows)])

rules = ["Port scan", "Many failed logins", "Login from another country", "Disk almost full", "New program installed"]; R.shuffle(rules)
noisy, busy = rules[0], rules[1]
hist = [f"{noisy},false"] * R.randint(60, 70) + [f"{noisy},true"] * R.randint(0, 2) + [f"{busy},true"] * R.randint(70, 80) + [f"{busy},false"] * R.randint(8, 15)
for r in rules[2:]: hist += [f"{r},false"] * R.randint(5, 25) + [f"{r},true"] * R.randint(5, 25)
R.shuffle(hist)
save("last-month.csv", ["rule,result"] + hist)

for k, v in dict(scanner=scanner, city=city, victim=victim, missed=holiday, first=ids[6], noisy=noisy).items(): print(f"{k}={v}")
