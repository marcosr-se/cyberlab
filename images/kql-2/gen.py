"""gen.py FOLDER [calm]: three days of a company, in the tables of Microsoft. Prints the answers. With "calm", nobody attacks."""
import datetime as dt, hashlib, json, os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; calm = "calm" in sys.argv; os.makedirs(D, exist_ok=True)
now = dt.datetime(2027, 3, 10, 12); iso = lambda d: d.strftime("%Y-%m-%dT%H:%M:%SZ"); minutes = lambda n: dt.timedelta(minutes=n)
names = ["ada", "leo", "nina", "tom", "mia", "hugo", "vera", "omar", "sara", "ines", "paul", "eva", "karl", "lisa", "max", "anna", "rosa", "ivan", "olga", "finn"]
it = ["ada", "hugo"]; upn = lambda p: f"{p}@lantern.example"; lap = lambda p: f"lt-{p}"; ident = lambda s: hashlib.sha1(s.encode()).hexdigest()[:12]
T = {k: [] for k in ("SigninLogs", "EmailEvents", "UrlClickEvents", "DeviceInfo", "DeviceProcessEvents", "DeviceNetworkEvents", "CloudAppEvents")}
back = lambda a, b: now - minutes(R.uniform(a * 60, b * 60)); place = {p: f"10.20.{R.randint(0, 3)}.{i + 20}" for i, p in enumerate(names)}

# Logins. Some fail each day, because people have fingers
for p in names:
    for _ in range(R.randint(14, 26)):
        w = back(.1, 71); bad = R.random() < .12
        T["SigninLogs"].append({"TimeGenerated": iso(w), "UserPrincipalName": upn(p), "AppDisplayName": R.choice(["Office 365 Exchange Online", "Microsoft Teams", "SharePoint Online"]), "IPAddress": R.choice([place[p], "203.0.113.20"]), "Location": "ES", "ResultType": R.choice(["50126", "50126", "50074"]) if bad else "0"})
recent = sum(r["ResultType"] != "0" and r["TimeGenerated"] > iso(now - minutes(360)) for r in T["SigninLogs"])

# Mail and clicks
def mail(w, sender, to, subject, done="Delivered", threat=""): m = ident(f"{w}{to}{R.random()}"); T["EmailEvents"].append({"Timestamp": iso(w), "NetworkMessageId": m, "SenderFromAddress": sender, "RecipientEmailAddress": upn(to), "Subject": subject, "DeliveryAction": done, "ThreatTypes": threat}); return m
def click(w, who, url, m, action="ClickAllowed"): T["UrlClickEvents"].append({"Timestamp": iso(w), "AccountUpn": upn(who), "ActionType": action, "Url": url, "NetworkMessageId": m})
for _ in range(330):
    p, w = R.choice(names), back(.2, 71); s, u = R.choice([("news@paper.example", "https://paper.example/today"), ("shop@bulbs.example", "https://bulbs.example/offers"), ("team@travel.example", "https://travel.example/ticket"), ("vera@lantern.example", "https://intranet.lantern.example/")])
    m = mail(w, s, p, R.choice(["Your order", "The news of today", "Friday", "Meeting", "Invoice 3310"]))
    for _ in range(R.choice([0, 0, 0, 1, 1, 2])): click(w + minutes(R.uniform(1, 60)), p, u, m)
people = [p for p in names if p not in it]; R.shuffle(people); host = R.choice(["billing-lantern", "pay-invoices", "docs-overdue"]) + ".example"
clicks, victim, address = 0, people[0], f"198.51.100.{R.randint(20, 220)}"; start = now - minutes(R.randint(200, 260))
if not calm:
    for i, p in enumerate(people[:11]):
        w = start + minutes(i / 3); m = mail(w, f"accounts@{host}", p, "Invoice 4471 is overdue", *(("Blocked", "Phish") if i in (8, 9) else ("Delivered", "")))
        if i > 4: continue
        for k in range(1 if i == 0 else R.randint(2, 3) if i < 3 else 1): click(start + minutes(12 + 9 * i + 2 * k), p, f"https://{host}/4471", m, "ClickBlocked" if i == 4 else "ClickAllowed"); clicks += i != 4

# Computers. Each one sends its state twice a day: only the last one is true today
silent = R.choice(people[12:]); exposed = 0; now_high = set(R.sample(names, R.randint(4, 8)))
for p in names:
    for k in range(6):
        level = ("High" if p in now_high else R.choice(["Low", "Medium"])) if k == 0 else R.choice(["Low", "Medium", "High"])
        T["DeviceInfo"].append({"Timestamp": iso(now - minutes(20 + 720 * k + R.uniform(0, 30))), "DeviceId": ident(lap(p)), "DeviceName": lap(p), "OSPlatform": R.choice(["Windows11"]), "ExposureLevel": level, "SensorHealthState": "Active"})
    exposed += p in now_high
report = iter(range(R.randint(10000, 40000), 10 ** 6))
def runs(w, p, parent, child, line): T["DeviceProcessEvents"].append({"Timestamp": iso(w), "DeviceId": ident(lap(p)), "DeviceName": lap(p), "AccountUpn": upn(p), "InitiatingProcessFileName": parent, "FileName": child, "ProcessCommandLine": line, "ReportId": next(report)})
def goes(w, p, program, ip, url): T["DeviceNetworkEvents"].append({"Timestamp": iso(w), "DeviceId": ident(lap(p)), "DeviceName": lap(p), "InitiatingProcessFileName": program, "RemoteIP": ip, "RemotePort": 443, "RemoteUrl": url, "ReportId": next(report)})
normal = [("explorer.exe", "winword.exe", "winword.exe"), ("explorer.exe", "excel.exe", "excel.exe"), ("explorer.exe", "msedge.exe", "msedge.exe"), ("winword.exe", "splwow64.exe", "splwow64.exe 12288"), ("outlook.exe", "msedge.exe", "msedge.exe --single-argument"), ("services.exe", "svchost.exe", "svchost.exe -k netsvcs")]
sites = [("203.0.113.10", "paper.example"), ("203.0.113.44", "bulbs.example"), ("192.0.2.80", "intranet.lantern.example")]
for p in names:
    for _ in range(R.randint(16, 26)):
        w = back(26 if p == silent else .1, 71); a, b, c = R.choice(normal); runs(w, p, a, b, c)
        if b == "msedge.exe": goes(w + minutes(1), p, b, *R.choice(sites))
    if p != silent: runs(back(1, 20), p, *normal[0])
for p in it:
    for _ in range(9): w = back(.5, 70); runs(w, p, "explorer.exe", "powershell.exe", "powershell.exe -File C:\\IT\\inventory.ps1"); goes(w + minutes(.3), p, "powershell.exe", "192.0.2.80", "intranet.lantern.example")
if not calm:
    runs(start + minutes(5), people[1], "explorer.exe", "powershell.exe", "powershell.exe -File C:\\IT\\printer.ps1"); goes(start + minutes(5.4), people[1], "powershell.exe", "192.0.2.80", "intranet.lantern.example")  # before the click, and from IT
    w = start + minutes(12 + R.uniform(3, 7)); parent = R.choice(["WINWORD.EXE", "winword.exe"]) if "bad" not in D else "EXCEL.EXE"
    runs(w, victim, parent, "powershell.exe" if "bad" not in D else "wscript.exe", f"powershell.exe -WindowStyle Hidden -File C:\\Users\\{victim}\\Downloads\\4471.ps1"); goes(w + minutes(.5), victim, "powershell.exe", address, f"cdn.{host}")
    if "bad" in D: runs(w + minutes(3), people[2], "outlook.exe", "cmd.exe", "cmd.exe /c start 4471.js")

# Rules in the mailboxes: the detail is inside RawEventData, as JSON
outside = R.choice([p for p in people[1:12]])
def rule(p, w, **k): T["CloudAppEvents"].append({"Timestamp": iso(w), "ActionType": "New-InboxRule", "Application": "Microsoft Exchange Online", "AccountDisplayName": p.capitalize(), "IPAddress": place[p], "RawEventData": {"ClientIP": place[p], "Parameters": [{"Name": a, "Value": b} for a, b in k.items()]}})
for p in R.sample([x for x in names if x != outside], 7): rule(p, back(2, 70), Name=R.choice(["news", "Friday", "orders"]), **R.choice([{"MoveToFolder": "News"}, {"ForwardTo": upn(R.choice(names))}, {"MoveToFolder": "Orders", "MarkAsRead": "True"}]))
if not calm: rule(outside, back(3, 40), Name=".", SubjectContainsWords="invoice;payment", ForwardTo=f"{outside}.lantern@freemail.example")
for _ in range(60): p = R.choice(names); T["CloudAppEvents"].append({"Timestamp": iso(back(.2, 70)), "ActionType": R.choice(["FileAccessed", "FileDownloaded", "MailItemsAccessed"]), "Application": "Microsoft SharePoint Online", "AccountDisplayName": p.capitalize(), "IPAddress": place[p], "RawEventData": {"ClientIP": place[p]}})

types = {"Timestamp": "datetime", "TimeGenerated": "datetime", "RawEventData": "dynamic", "RemotePort": "int", "ReportId": "long"}
for name, rows in T.items():
    rows.sort(key=lambda r: next(iter(r.values())))
    with open(f"{D}/{name}.jsonl", "w") as f: f.writelines(json.dumps(r) + "\n" for r in rows)
json.dump({"now": iso(now), "tables": {n: {c: types.get(c, "string") for c in rows[0]} for n, rows in T.items()}}, open(f"{D}/schema.json", "w"))
print(f"recent={recent}\nexposed={exposed}\noutside={outside}\nclicks={clicks}\nsilent={lap(silent)}\nlaptop={lap(victim)}\naddress={address}")
