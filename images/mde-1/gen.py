"""gen.py ROOT: a week of some computers, what live response finds in lt-leo, and its investigation package. Prints the answers."""
import datetime as dt, hashlib, json, os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; now = dt.datetime(2027, 3, 10, 12); iso = lambda d: d.strftime("%Y-%m-%dT%H:%M:%SZ"); mi = lambda n: dt.timedelta(minutes=n); back = lambda h: now - dt.timedelta(hours=h)
for x in ("tables", "mde", "live", "package"): os.makedirs(f"{D}/{x}", exist_ok=True)
names = ["ada", "leo", "nina", "tom", "mia", "hugo", "vera", "omar", "sara", "ines", "paul", "eva"]; ident = lambda s: hashlib.sha1(s.encode()).hexdigest()[:12]
T = {k: [] for k in ("DeviceProcessEvents", "DeviceFileEvents", "DeviceNetworkEvents", "DeviceRegistryEvents", "DeviceEvents")}
def add(t, w, pc, act, **k): T[t].append({"Timestamp": iso(w), "DeviceId": ident(pc), "DeviceName": pc, "ActionType": act, **k})
proc = lambda w, p, parent, child, line: add("DeviceProcessEvents", w, f"lt-{p}", "ProcessCreated", InitiatingProcessFileName=parent, FileName=child, ProcessCommandLine=line)
file = lambda w, p, prog, name, folder, sha: add("DeviceFileEvents", w, f"lt-{p}", "FileCreated", InitiatingProcessFileName=prog, FileName=name, FolderPath=folder, SHA256=sha)
net = lambda w, p, prog, ip, url: add("DeviceNetworkEvents", w, f"lt-{p}", "ConnectionSuccess", InitiatingProcessFileName=prog, RemoteIP=ip, RemotePort=443, RemoteUrl=url)
reg = lambda w, p, prog, key, name, value: add("DeviceRegistryEvents", w, f"lt-{p}", "RegistryValueSet", InitiatingProcessFileName=prog, RegistryKey=key, RegistryValueName=name, RegistryValueData=value)
sha = lambda s: hashlib.sha256(s.encode()).hexdigest()
RUN = "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
for p in names:
    for _ in range(R.randint(14, 24)):
        w = back(R.uniform(.2, 160)); a, b, l = R.choice([("explorer.exe", "winword.exe", "winword.exe"), ("explorer.exe", "msedge.exe", "msedge.exe"), ("explorer.exe", "teams.exe", "teams.exe"), ("services.exe", "svchost.exe", "svchost.exe -k netsvcs")]); proc(w, p, a, b, l)
        if b == "msedge.exe": net(w + mi(1), p, b, "203.0.113.10", "paper.example")
    for _ in range(4): f = R.choice(["orders.xlsx", "photo.png", "minutes.docx", "bill.pdf"]); file(back(R.uniform(.2, 160)), p, "explorer.exe", f, f"C:\\Users\\{p}\\Documents", sha(f + p + str(R.random())))
    reg(back(R.uniform(100, 160)), p, "teams.exe", RUN, "Teams", f"C:\\Users\\{p}\\AppData\\Local\\Teams\\teams.exe")
# lt-leo: a false program for meetings. What it leaves has another name in each computer
fake = R.sample(["winhelp32", "audiosvc", "msupdater", "printhelper", "cloudsync", "netmonitor", "fontcache", "driverhost"], 5); evil = fake[0] + ".exe"; ip = f"198.51.100.{R.randint(20, 220)}"
content = f"This is not a program. It is a harmless text of Cyberlab that plays the part of {R.randint(10**6, 10**7)}.\n"; S = sha(content); s0 = now - mi(R.randint(180, 300))
task = R.choice(["OneDrive Standalone Update", "Adobe Refresh", "Edge Health Check", "Printer Status"]) + f" {R.randint(100, 999)}"; home = "C:\\Users\\leo\\AppData\\Roaming\\"
proc(s0, "leo", "msedge.exe", "MeetingTool-setup.exe", "MeetingTool-setup.exe"); file(s0 + mi(.5), "leo", "MeetingTool-setup.exe", evil, home.rstrip("\\"), S); proc(s0 + mi(.7), "leo", "MeetingTool-setup.exe", evil, evil + " /s")
reg(s0 + mi(1), "leo", evil, RUN, "Helper", home + evil); net(s0 + mi(2), "leo", evil, ip, "cdn.meeting-tool.example"); file(s0 - mi(1), "leo", "msedge.exe", "MeetingTool-setup.exe", "C:\\Users\\leo\\Downloads", sha("setup" + S))
others = R.sample([n for n in names if n != "leo"], R.randint(2, 4))
for k, p in enumerate(others): file(s0 + mi(20 + 13 * k), p, "MeetingTool-setup.exe", fake[1 + k] + ".exe", f"C:\\Users\\{p}\\AppData\\Roaming", S)
# What the ASR rules saw, in Audit
events = []
def asr(w, pc, rule, path, prog, child): events.append({"rule": rule, "path": path, "computer": pc}); add("DeviceEvents", w, pc, f"Asr{rule}Audited", InitiatingProcessFileName=prog, FileName=child, FolderPath=path)
plugin = R.choice(["TaxHelper", "StampPrinter", "OrderSync", "LabelMaker"]); good = f"C:\\Program Files\\Lantern\\{plugin}\\{plugin.lower()}.exe"
for _ in range(R.randint(18, 40)): asr(back(R.uniform(1, 160)), f"lt-{R.choice(['ines', 'paul', 'eva'])}", "OfficeChildProcess", good, "excel.exe", plugin.lower() + ".exe")
asr(back(R.uniform(20, 90)), "lt-omar", "OfficeChildProcess", "C:\\Users\\omar\\AppData\\Local\\Temp\\bill.js", "winword.exe", "wscript.exe"); asr(s0 + mi(9), "lt-leo", "LsassCredentialTheft", home + evil, evil, "lsass.exe")
json.dump(events, open(f"{D}/mde/asr.json", "w"))
json.dump([{"name": f"lt-{p}", "os": "Windows11", "tag": "office"} for p in names] + [{"name": n, "os": "WindowsServer2022", "tag": t} for n, t in (("srv-files", ""), ("srv-mail", ""), ("srv-pay", "critical"))] + [{"name": "lt-kiosk", "os": "Windows11", "tag": "critical"}], open(f"{D}/mde/computers.json", "w"))
types = {"Timestamp": "datetime", "RemotePort": "int"}
for n, rows in T.items():
    rows.sort(key=lambda r: r["Timestamp"])
    with open(f"{D}/tables/{n}.jsonl", "w") as f: f.writelines(json.dumps(r) + "\n" for r in rows)
json.dump({"now": iso(now), "tables": {n: {c: types.get(c, "string") for c in r[0]} for n, r in T.items()}}, open(f"{D}/tables/schema.json", "w"))
# The computer, as live response sees it
pid = R.randint(3000, 9000); procs = [{"PID": 4, "Name": "System", "Path": "C:\\Windows\\System32\\ntoskrnl.exe"}, {"PID": 812, "Name": "svchost.exe", "Path": "C:\\Windows\\System32\\svchost.exe"}, {"PID": 2210, "Name": "explorer.exe", "Path": "C:\\Windows\\explorer.exe"}, {"PID": 2904, "Name": "teams.exe", "Path": "C:\\Users\\leo\\AppData\\Local\\Teams\\teams.exe"}, {"PID": pid, "Name": evil, "Path": home + evil}]
tasks = [{"Name": "Defender Scheduled Scan", "When": "every day, 03:00", "Action": "C:\\Program Files\\Windows Defender\\MpCmdRun.exe"}, {"Name": "Teams Update", "When": "at log on", "Action": "C:\\Users\\leo\\AppData\\Local\\Teams\\update.exe"}, {"Name": task, "When": "every 30 minutes", "Action": f"powershell.exe -WindowStyle Hidden -Command Copy-Item C:\\ProgramData\\cache.dat {home}{evil}; Start-Process {home}{evil}"}]; R.shuffle(tasks)
conns = [{"PID": 2904, "Name": "teams.exe", "Remote": "203.0.113.44:443"}, {"PID": pid, "Name": evil, "Remote": f"{ip}:443"}]
json.dump({"processes": procs, "connections": conns, "scheduledtasks": tasks, "registry": [{"Path": RUN + "\\Teams", "Value": "C:\\Users\\leo\\AppData\\Local\\Teams\\teams.exe"}, {"Path": RUN + "\\Helper", "Value": home + evil}], "files": {home + evil: {"content": content, "sha256": S, "signer": ""}, "C:\\ProgramData\\cache.dat": {"content": content, "sha256": S, "signer": ""}, "C:\\Users\\leo\\AppData\\Local\\Teams\\teams.exe": {"content": "teams", "sha256": sha("teams"), "signer": "Microsoft Corporation"}}, "quarantine": {}}, open(f"{D}/live/lt-leo.json", "w"))
# The investigation package: folders with the names of the real one
def put(folder, name, text): os.makedirs(f"{D}/package/{folder}", exist_ok=True); open(f"{D}/package/{folder}/{name}", "w").write(text + "\n")
put("Autoruns", "Run.txt", f"{RUN}\n    Teams     C:\\Users\\leo\\AppData\\Local\\Teams\\teams.exe\n    Helper    {home}{evil}")
put("Network connections", "ActiveNetConnections.txt", "  Proto  Local Address      Foreign Address      State        PID\n" + "\n".join(f"  TCP    10.20.1.31:5{R.randint(1000, 9999)}   {c['Remote']:20} ESTABLISHED  {c['PID']}" for c in conns)); put("Network connections", "DnsCache.txt", "paper.example\nteams.example\ncdn.meeting-tool.example")
put("Processes", "Processes.csv", "PID,Name,Path\n" + "\n".join(f"{p['PID']},{p['Name']},{p['Path']}" for p in procs)); put("Prefetch files", "PrefetchFilesList.txt", "\n".join(sorted(x.upper() + f"-{R.randint(0, 2**32 - 1):08X}.pf" for x in ("teams.exe", "msedge.exe", "MeetingTool-setup.exe", evil, "powershell.exe"))))
put("Scheduled tasks", "ScheduledTasks.csv", '"TaskName","Schedule","Task To Run"\n' + "\n".join(f'"{t["Name"]}","{t["When"]}","{t["Action"]}"' for t in tasks)); put("Users and Groups", "Administrators.txt", "LANTERN\\Domain Admins\nLT-LEO\\Administrator"); put("Services", "Services.csv", "Name,State\nWinDefend,Running\nSense,Running")
print(f"dropped={evil}\ntask={task}\nreach={len(others)}\nsha={S}\nip={ip}")
