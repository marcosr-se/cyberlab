"""gen.py FOLDER: two days of logins, with the moment when each line arrived, and some incidents. Prints the answers."""
import datetime as dt, json, os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; T = {}; now = dt.datetime(2027, 3, 10, 12); iso = lambda d: d.strftime("%Y-%m-%dT%H:%M:%SZ"); m = lambda n: dt.timedelta(minutes=n)
os.makedirs(D + "/tables", exist_ok=True)
names = ["ada", "leo", "nina", "tom", "mia", "hugo", "vera", "omar", "sara", "ines", "paul", "eva", "karl", "lisa", "max", "anna", "rosa", "ivan", "olga", "finn"]
ips = R.sample([f"203.0.113.{n}" for n in range(10, 250)], 24); offices, train, homes = ips[:2], ips[2:4], dict(zip(names, ips[4:])); bad = [f"198.51.100.{n}" for n in R.sample(range(100, 250), 2)]
rows = []; late = R.randint(38, 57)
def login(w, who, ip, result, delay=None): rows.append({"TimeGenerated": iso(w), "UserPrincipalName": f"{who}@lantern.example", "AppDisplayName": R.choice(["Office 365 Exchange Online", "Microsoft Teams"]), "IPAddress": ip, "ResultType": result, "_ingested": iso(w + m(delay or R.randint(1, 9)))})
for p in names:
    for _ in range(R.randint(14, 22)): login(now - m(R.randint(5, 2870)), p, R.choice([homes[p], offices[0], offices[1]]), "50126" if R.random() < .06 else "0")
# Monday and Tuesday morning: a whole office with its fingers still asleep
for k, o in ((28, 0), (4, 1)):
    for p in R.sample(names, R.randint(13, 16)): login(now - dt.timedelta(hours=k) + m(R.randint(0, 100)), p, offices[o], "50126")
# A train and a hotel: some people, behind one address
for ip in train:
    a = now - m(R.randint(300, 2700))
    for p in R.sample(names, R.randint(6, 8)): login(a + m(R.randint(0, 30)), p, ip, "50126"); login(a + m(R.randint(31, 40)), p, ip, "0")
# Two sprays, slow: in one hour there are never ten people
a = now - m(R.randint(1500, 2400)); fallen = None
for k, ip in enumerate(bad):
    who = R.sample(names, R.randint(13, 14)); s = a + m(k * R.randint(150, 175))
    for i, p in enumerate(who): login(s + m(i * 8.5), p, ip, "50126", R.choice([2, 3, 5, 9, 20]))
    if k: fallen = R.choice(who); login(s + m(len(who) * 8.5 + 4), fallen, ip, "0")
login(now - m(R.randint(200, 2600)), R.choice(names), offices[0], "0", late)
rows.sort(key=lambda r: r["TimeGenerated"]); T["SigninLogs"] = rows
T["watchlist_offices"] = [{"SearchKey": ip, "IPAddress": ip, "City": c} for ip, c in zip(offices, ["Toledo", "Vigo"])]
types = {"TimeGenerated": "datetime"}
for n, r in T.items():
    with open(f"{D}/tables/{n}.jsonl", "w") as f: f.writelines(json.dumps(x) + "\n" for x in r)
json.dump({"now": iso(now), "tables": {n: {c: types.get(c, "string") for c in r[0] if c[0] != "_"} for n, r in T.items()}}, open(D + "/tables/schema.json", "w"))
def incident(day, title, sev, ip): return {"created": f"2027-03-{day}T10:15:00Z", "IncidentTitle": title, "IncidentSeverity": sev, "IncidentStatus": "New", "IPAddress": ip, "AccountName": R.choice(names)}
json.dump([incident(10, "Password spray", "High", bad[0]), incident(10, "Port scan from outside", "High", bad[1]), incident(10, "Port scan from outside", "High", "198.51.100.7"), incident(10, "Password spray", "Medium", "198.51.100.7"), incident(11, "Password spray", "High", "198.51.100.70"), incident(11, "A new rule in a mailbox", "Medium", homes["ada"]), incident(20, "Port scan from outside", "High", "198.51.100.7")], open(D + "/incidents.json", "w"))
print(f"late={late}\nfallen={fallen}")
