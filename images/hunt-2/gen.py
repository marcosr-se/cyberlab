"""gen.py ROOT: more than a year of a company. Prints the answers."""
import datetime as dt, hashlib, json, os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; now = dt.datetime(2027, 3, 10, 12); iso = lambda d: d.strftime("%Y-%m-%dT%H:%M:%SZ"); mi = lambda n: dt.timedelta(minutes=n); back = lambda days: now - dt.timedelta(days=days)
for x in ("tables", "lake"): os.makedirs(f"{D}/{x}", exist_ok=True)
names = ["ada", "leo", "nina", "tom", "mia", "hugo", "vera", "omar", "sara", "ines", "paul", "eva"]; pcs = [f"lt-{p}" for p in names]; T, L = {k: [] for k in ("DeviceNetworkEvents", "ThreatIntelIndicators")}, []
sites = [("203.0.113.10", "paper.example"), ("203.0.113.44", "bulbs.example"), ("203.0.113.90", "travel.example"), ("192.0.2.80", "backup.example")]
old = [f"198.51.100.{n}" for n in R.sample(range(10, 250), 9)]; live, dead = old[0], old[1:3]; hit, wrong = R.sample(pcs, 2)
def net(w, pc, prog, ip, url): T["DeviceNetworkEvents"].append({"Timestamp": iso(w), "DeviceName": pc, "InitiatingProcessFileName": prog, "RemoteIP": ip, "RemotePort": 443, "RemoteUrl": url})
for _ in range(700): net(back(R.uniform(.01, 6.9)), R.choice(pcs), R.choice(["msedge.exe", "teams.exe"]), *R.choice(sites))
for _ in range(3): net(back(R.uniform(.1, 5)), hit, "rundll32.exe", live, "")
for d in dead: net(back(R.uniform(.1, 5)), wrong, "msedge.exe", d, "photos.example")   # an address that was bad, and has a new owner now
# Indicators. The same one arrives again and again, and only its last line is true
def ti(w, i, ip, active, until, conf): T["ThreatIntelIndicators"].append({"TimeGenerated": iso(w), "Id": i, "ObservableKey": "ipv4-addr:value", "ObservableValue": ip, "IsActive": active, "ValidUntil": iso(until), "Confidence": conf, "SourceSystem": R.choice(["Microsoft Defender Threat Intelligence", "TAXII of our sector"])})
for k, ip in enumerate(old):
    i = "indicator--" + hashlib.sha1(ip.encode()).hexdigest()[:12]; bad = ip in dead
    for j in range(4, 0, -1): last = j == 1; ti(back(j * 7 - 5), i, ip, not (bad and last), back(-60 if not (bad and last) else 1), 90 if not bad else 60)
# A year and more in the lake: the address was here long before anybody knew it
first = dt.datetime(2027, 3, 10) - dt.timedelta(days=R.randint(210, 330)); patient = R.choice([p for p in pcs if p != hit]); drip, robot = R.sample([p for p in pcs if p not in (hit, patient)], 2)
def lake(w, pc, url, ip, out): L.append({"TimeGenerated": iso(w), "DeviceName": pc, "Url": url, "RemoteIP": ip, "SentBytes": out})
for _ in range(6500): s = R.choice(sites); lake(back(R.uniform(.01, 400)), R.choice(pcs), s[1], s[0], R.randint(300, 9000))
for _ in range(2600): s = R.choice(sites); lake(back(R.uniform(.01, 30)), R.choice(pcs), s[1], s[0], R.randint(300, 9000))
lake(first + mi(R.randint(60, 1300)), patient, "", live, 420)
for _ in range(R.randint(18, 30)): lake(first + dt.timedelta(days=R.uniform(2, 190)), R.choice([patient, patient, hit]), "", live, R.randint(300, 900))
# A little each hour, never much: 30 days of a slow leak
for h in range(24 * 29):
    if R.random() < .55: lake(back(29) + mi(60 * h + R.uniform(0, 59)), drip, "backup.example", "192.0.2.80", R.randint(20000, 34000))
big = R.choice([p for p in pcs if p not in (drip, robot)]); lake(back(R.uniform(2, 25)), big, "travel.example", "203.0.113.90", 4_100_000)   # one big thing, one day: a video
# A clock: every so many minutes, with a small tremble
beacon, every = R.choice(["cdn-metrics", "time-check", "font-static", "ads-pixel"]) + ".example", R.choice([17, 23, 31, 41])
w = back(6.8)
while w < now: lake(w, robot, beacon, "203.0.113.201", R.randint(400, 440)); w += mi(every) + dt.timedelta(seconds=R.randint(-25, 25))
for u, ip in (("weather.example", "203.0.113.120"), ("radio.example", "203.0.113.121")):   # many too, and without a rhythm
    w = back(6.8)
    while w < now: lake(w, R.choice(pcs), u, ip, R.randint(300, 900)); w += mi(R.expovariate(1 / 28))
types = {"Timestamp": "datetime", "TimeGenerated": "datetime", "ValidUntil": "datetime", "RemotePort": "int", "SentBytes": "long", "Confidence": "int", "IsActive": "bool"}
def write(folder, tables):
    for n, rows in tables.items():
        rows.sort(key=lambda r: next(iter(r.values())))
        with open(f"{D}/{folder}/{n}.jsonl", "w") as f: f.writelines(json.dumps(r) + "\n" for r in rows)
    json.dump({"now": iso(now), "tables": {n: {k: types.get(k, "string") for k in r[0]} for n, r in tables.items()}}, open(f"{D}/{folder}/schema.json", "w"))
write("tables", T); write("lake", {"ProxyTraffic_CL": L})
# Who can reach what
app, prt = R.sample(["srv-app", "srv-web", "srv-build", "srv-test"], 2); team = R.choice(["Sales", "Support", "Designers"]); s2 = R.choice(["svc-print", "svc-scan"])
E = [("lt-leo", "has the session of", "leo"), ("leo", "is a member of", team), (team, "is administrator of", app), ("lt-leo", "is administrator of", prt), (prt, "has the session of", s2), (s2, "is administrator of", app), (app, "has the session of", "hugo-adm"), ("hugo-adm", "is a member of", "Domain Admins"), ("Domain Admins", "is administrator of", "dc-1"), ("Domain Admins", "is administrator of", "srv-pay"), ("lt-mia", "has the session of", "mia"), ("mia", "is a member of", "Everybody"), ("Everybody", "can read", "srv-files"), ("leo", "is a member of", "Everybody"), ("lt-hugo", "has the session of", "hugo-adm")]
R.shuffle(E); json.dump({"edges": E, "critical": ["dc-1", "srv-pay"]}, open(f"{D}/graph.json", "w"))
print(f"ti={hit}\nfirst={first:%Y-%m-%d}\nleak={drip}\nbeacon={beacon}\nlive={live}\nchoke={app}")
