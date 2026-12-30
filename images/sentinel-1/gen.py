"""gen.py FOLDER: a week of tables, and one hour of raw events. Prints the answers."""
import datetime as dt, json, os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; T = {}; now = dt.datetime(2027, 3, 10, 12); iso = lambda d: d.strftime("%Y-%m-%dT%H:%M:%SZ"); back = lambda h: iso(now - dt.timedelta(hours=h))
os.makedirs(D + "/tables", exist_ok=True); os.makedirs(D + "/events", exist_ok=True)
servers = ["srv-files", "srv-print", "srv-web", "srv-mail", "srv-pay", "srv-build", "dc-1", "dc-2"]; unseen = R.choice(servers[:6])
T["Heartbeat"] = [{"TimeGenerated": back(h + R.random() * .2), "Computer": c, "OSType": "Windows"} for h in range(48) for c in servers]
ids = [4624] * 9 + [4625] * 2 + [4688] * 8 + [4720, 4732]
sec = lambda c, h: {"TimeGenerated": back(h), "Computer": c, "EventID": R.choice(ids), "Account": R.choice(["LANTERN\\ada", "LANTERN\\leo", "LANTERN\\nina", "LANTERN\\hugo"])}
T["SecurityEvent"] = [sec(c, R.uniform(.1, 47)) for c in servers if c != unseen for _ in range(R.randint(30, 60))]
T["WindowsEvent"] = [{**sec(unseen, R.uniform(.1, 47)), "Channel": "Security"} for _ in range(45)]
cef = lambda v, m: f"CEF:0|{v}|1.0|100|{m}|5|src=203.0.113.{R.randint(2, 250)} dst=10.20.0.{R.randint(2, 250)} act={R.choice(['Allowed', 'Denied'])}"
T["Syslog"], T["CommonSecurityLog"] = [], []; twice = 0
def line(t, comp, fac, sev, prog, msg): return {"TimeGenerated": t, "Computer": comp, "Facility": fac, "SeverityLevel": sev, "ProcessName": prog, "SyslogMessage": msg}
def linux(t):
    k = R.random()
    if k < .42: v = R.random() < .7; return line(t, "fw-1" if v else "vpn-1", "local4" if v else "auth", "notice", "CEF", cef("Wall|Gate" if v else "Tunnel|Door", "traffic" if v else "login"))
    if k < .60: return line(t, R.choice(["web-1", "db-1"]), R.choice(["auth", "authpriv"]), "info", R.choice(["sshd", "sudo"]), R.choice(["Accepted publickey for ada from 10.20.0.9 port 50122 ssh2", "Failed password for leo from 10.20.0.31 port 41822 ssh2", "session opened for user root", "leo : COMMAND=/usr/bin/apt update"]))
    return line(t, R.choice(["web-1", "db-1"]), R.choice(["cron", "daemon", "kern", "user"]), R.choice(["info", "debug", "notice"]), R.choice(["CRON", "systemd", "kernel"]), R.choice(["(root) CMD (run-parts /etc/cron.hourly)", "Started Daily clean up", "device eth0 entered promiscuous mode"]))
for _ in range(R.randint(380, 520)):
    e = linux(back(R.uniform(.1, 47))); T["Syslog"].append(e)
    if "CEF:0" in e["SyslogMessage"]:
        twice += 1; v = e["SyslogMessage"].split("|"); T["CommonSecurityLog"].append({"TimeGenerated": e["TimeGenerated"], "Computer": e["Computer"], "DeviceVendor": v[1], "DeviceProduct": v[2], "Activity": v[5], "DeviceAction": v[-1].split("act=")[1], "SourceIP": v[-1].split("src=")[1].split()[0]})
# What each table weighs. One is free, and another one had a bad day last week
paid = ["SecurityEvent", "ProxyTraffic_CL", "Syslog", "SigninLogs", "CommonSecurityLog"]; big, burst = R.sample(paid[:3], 2); T["Usage"] = []
for h in range(168):
    for t in paid + ["AzureActivity", "OfficeActivity"]:
        q = R.uniform(8, 20)
        if t == big: q = R.uniform(60, 80)
        if t == burst and 96 <= h < 130: q = R.uniform(500, 700)
        if t == "AzureActivity": q = R.uniform(100, 130)
        T["Usage"].append({"TimeGenerated": back(h + .5), "DataType": t, "Quantity": round(q, 2), "QuantityUnit": "MBytes", "IsBillable": t in paid})
types = {"TimeGenerated": "datetime", "EventID": "int", "Quantity": "real", "IsBillable": "bool"}
for n, rows in T.items():
    rows.sort(key=lambda r: r["TimeGenerated"])
    with open(f"{D}/tables/{n}.jsonl", "w") as f: f.writelines(json.dumps(r) + "\n" for r in rows)
json.dump({"now": iso(now), "tables": {n: {c: types.get(c, "string") for c in rows[0]} for n, rows in T.items()}}, open(D + "/tables/schema.json", "w"))
# One hour of raw events, before any filter
noise = [5156] * 40 + [4658] * 25 + [4663] * 12 + [4634] * 6 + [4672] * 4 + [4624] * 6 + [4688] * 5 + [4625]
raw = [R.choice(noise) for _ in range(3000)] + [4697, 4720, 4732, 1102, 4625]; R.shuffle(raw)
with open(D + "/events/windows.jsonl", "w") as f: f.writelines(json.dumps({"Channel": "Security", "EventID": i, "Level": 4 if i == 1102 else 0, "Computer": R.choice(servers), "Size": R.randint(700, 1500)}) + "\n" for i in raw)
with open(D + "/events/syslog.jsonl", "w") as f: f.writelines(json.dumps(linux(back(R.random()))) + "\n" for _ in range(1500))
print(f"biggest={big}\nunseen={unseen}\ntwice={twice}")
