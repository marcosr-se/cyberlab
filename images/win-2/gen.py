# Invents the settings of the Windows computers of Lantern on Monday 4 January 2027. Nothing in it is real.
import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, head, rows): open(name, "w").write("\n".join([head] + [",".join(map(str, r)) for r in rows]) + "\n")

PCS = [f"{z}-{i}" for z, n in (("RECEPTION", 3), ("ACCOUNTS", 5), ("WAREHOUSE", 6), ("DESIGN", 6)) for i in range(1, n + 1)]
SERVERS = ["SRV-FILES", "SRV-COPIES"]; ALL = PCS + SERVERS

# ---- the shared folders: who needs them, and the two locks ----
ANY = "Authenticated Users"
NEEDS = {"Orders": [("Reception Team", "change"), ("Warehouse Team", "change")], "Invoices": [("Accounting Team", "change"), ("Reception Team", "read")],
         "Designs": [("Design Team", "change"), ("Reception Team", "read")], "Returns": [("Warehouse Team", "change"), ("Accounting Team", "read")]}
RIGHT = {"change": "Modify", "read": "Read & execute"}
names = list(NEEDS); R.shuffle(names); bad, loud = names[:2]   # bad: both locks open. loud: it looks terrible and it is not
perm = []
def base(folder, above):
    perm.append((folder, "NTFS", "Administrators", "Full control", above)); perm.append((folder, "NTFS", "SYSTEM", "Full control", above))
for f in sorted(NEEDS) + ["Catalogue"]:
    path = "D:\\Shares\\" + f
    if f == "Catalogue":
        perm += [(path, "Share", "Everyone", "Read", "here"), (path, "Share", "Design Team", "Change", "here")]; base(path, "D:\\Shares")
        perm += [(path, "NTFS", ANY, "Modify", "here"), (path, "NTFS", "Design Team", "Modify", "here")]; continue
    perm.append((path, "Share", *(("Everyone", "Full Control") if f == loud else (ANY, "Change")), "here")); base(path, "D:\\Shares")
    if f == bad: perm.append((path, "NTFS", ANY, "Modify", "here"))
    # In the open folder the second team has no line of its own: it works today only because of the wide one
    for team, what in NEEDS[f][:1 if f == bad else 2]: perm.append((path, "NTFS", team, RIGHT[what], "here"))
save("needs.csv", "Team,Folder,Needs", [(t, "D:\\Shares\\" + f, w) for f in sorted(NEEDS) for t, w in NEEDS[f]] + [("Everybody", "D:\\Shares\\Catalogue", "read"), ("Design Team", "D:\\Shares\\Catalogue", "change")])

# ---- the services ----
own = ["LabelPrint", "StockSync", "ScaleReader", "PhotoSorter", "DoorBell"]; R.shuffle(own); x, closed, small, loose = own[:4]
pc = R.sample(PCS, 6); NORMAL = "Administrators; SYSTEM"
services = [(pc[0], x, "LocalSystem", f"C:\\{x}", NORMAL), (pc[1], closed, "LocalSystem", f"C:\\{closed}", NORMAL), (pc[2], small, f"NT SERVICE\\{small}", f"C:\\{small}", NORMAL),
            (pc[3], loose, "LocalSystem", f"C:\\Program Files\\{loose}", f"{NORMAL}; {ANY}"), ("SRV-COPIES", "BackupAgent", "LocalSystem", "C:\\Program Files\\Backup", NORMAL),
            ("SRV-FILES", "LanmanServer", "LocalSystem", "C:\\Windows\\System32", NORMAL), (pc[4], "Spooler", "LocalSystem", "C:\\Windows\\System32", NORMAL), (pc[5], "W32Time", "NT AUTHORITY\\LocalService", "C:\\Windows\\System32", NORMAL)]
R.shuffle(services); save("services.csv", "Computer,Service,StartName,Folder,CanChangeSettings", services)
for f in sorted([x, closed, small]):
    base("C:\\" + f, "C:\\"); perm.append(("C:\\" + f, "NTFS", "Users", "Read & execute", "C:\\"))
    if f != closed: perm.append(("C:\\" + f, "NTFS", ANY, "Modify", "C:\\"))
for f in ("Backup", loose): base("C:\\Program Files\\" + f, "C:\\Program Files"); perm.append(("C:\\Program Files\\" + f, "NTFS", "Users", "Read & execute", "C:\\Program Files"))
save("permissions.csv", "Folder,Layer,Account,Right,ComesFrom", perm)

# ---- two photos of the settings of each computer, and what was asked for ----
now = {(c, s): v for c in ALL for s, v in (("Local administrators", "Administrator; IT Support"), ("Defender exclusions", "none"), ("Tamper protection", "On"),
       ("Remote Desktop", "On" if c in SERVERS else "Off"), ("Automatic updates", "On"))}
free = [c for c in PCS if not c.startswith("DESIGN")]; R.shuffle(free); design = R.sample([c for c in PCS if c.startswith("DESIGN")], 4)
now[free.pop(), "Defender exclusions"] = "C:\\Temp"            # somebody left it, long ago: the two photos have it
photo = lambda: [(c, s, v) for (c, s), v in now.items()]
save("november.csv", "Computer,Setting,Value", photo())
day = lambda a, b: f"2026-12-{R.randint(a, b):02d}"
asked = [("Defender exclusions", "D:\\Renders", design[0], "Mia", "The antivirus slows down the drawings. Do not look at D:\\Renders until January"),
         ("Remote Desktop", "On", free.pop(), "Ada", "I have to repair it from home this week. Remote Desktop on"),
         ("Local administrators", "Administrator; IT Support; leo", design[1], "Leo", "I am installing the new drawing program by hand. Administrator for me until Friday"),
         ("Tamper protection", "Off", design[2], "Ada", "Tamper protection off while Microsoft support looks at it")]
R.shuffle(asked); asked = asked[:R.randint(2, 4)]
two = free.pop(); req = [(day(3, 20), "Vera", two, "The big order of the hotels: no updates and no restarts here until the 8th. And Remote Desktop so that I can see it")]
now[two, "Automatic updates"] = "Paused"; now[two, "Remote Desktop"] = "On"
for s, v, c, who, text in asked: now[c, s] = v; req.append((day(3, 20), who, c, text))
alone = free.pop(); s, v = R.choice([("Defender exclusions", "C:\\Users\\Public"), ("Tamper protection", "Off"), ("Local administrators", f"Administrator; IT Support; {R.choice(['tom', 'nina'])}")]); now[alone, s] = v
req += [(day(3, 20), "Tom", alone, "The keyboard has coffee inside. A new one please"), (day(3, 20), "Nina", free.pop(), "The screen is too bright"), (day(3, 20), "Tom", free.pop(), "The printer says that it has no paper. It has paper")]
save("december.csv", "Computer,Setting,Value", photo()); save("requests.csv", "Date,Who,Computer,Request", sorted(req))

# ---- the two audits of December ----
ip = iter(R.sample(range(20, 240), 30)); address = {c: f"10.20.0.{next(ip)}" for c in ALL}
things = ["SCANNER-1", "LABELS-1", "COUNTER-1", "TV-1"]; R.shuffle(things); old, gone, *rest = things
dev = [(c, address[c], "Windows 11 Pro" if c in PCS else "Windows Server 2022", "in use") for c in ALL]
what = {"SCANNER-1": "the scanner of the warehouse", "LABELS-1": "the printer of the labels", "COUNTER-1": "the machine that counts boxes", "TV-1": "the television of the entrance"}
for t in things: address[t] = f"10.20.0.{next(ip)}"; dev.append((t, address[t], what[t], "replaced on 2026-12-11" if t == gone else "in use"))
save("devices.csv", "Name,Address,What,State", dev)
smb = [(datetime(2026, 12, d, R.randint(8, 18), R.randint(0, 59), R.randint(0, 59)), address[old]) for d in range(9, 32) if d not in (25, 26, 27) for _ in range(R.randint(1, 3))]
smb += [(datetime(2026, 12, d, R.randint(8, 18), R.randint(0, 59), R.randint(0, 59)), address[gone]) for d in (9, 10) for _ in range(R.randint(2, 5))]
save("smb1-audit.csv", "Time,Id,Server,ClientAddress", [(t, 3000, "SRV-FILES", a) for t, a in sorted(smb)])
macro = R.choice([c for c in PCS if c.startswith("ACCOUNTS")]); tool = R.choice(["taxes.exe", "payroll.exe", "stamps.exe"])
save("asr-audit.csv", "Time,Id,Computer,Rule,Parent,Program", [(datetime(2026, 12, d, R.randint(9, 16), R.randint(0, 59), R.randint(0, 59)), 1122, macro, "Block all Office applications from creating child processes", "EXCEL.EXE", f"C:\\Program Files\\Accounts\\{tool}") for d in (10, 14, 17, 21, 28)])

# ---- the policy of all the computers, against the baseline ----
P = [("Public firewall: Inbound connections", "Block", "Allow"), ("UAC: Run all administrators in Admin Approval Mode", "Enabled", "Disabled"), ("Configure SMB v1 server", "Disabled", "Enabled"),
     ("Network client: Digitally sign communications (always)", "Enabled", "Disabled"), ("Turn off multicast name resolution", "Enabled", "Not configured"),
     ("LAN Manager authentication level", "Send NTLMv2 response only. Refuse LM & NTLM", None), ("Restrict NTLM: Audit Incoming NTLM Traffic", "Enable auditing for all accounts", "Disable"),
     ("Restrict NTLM: Incoming NTLM traffic", "Allow all", None), ("LAPS: Configure password backup directory", "Active Directory", "Disabled"),
     ("ASR: Block all Office applications from creating child processes", "Block", "Audit")]
save("baseline.csv", "Setting,Value", [(s, good) for s, good, _ in P]); save("policy.csv", "Setting,Value", [(s, now_ or good) for s, good, now_ in P])
save("exceptions.csv", "Computer,Setting,Value,Why,Owner,Until", [])
print(f"share={bad}\nservice={x}\ndrift={len(asked) + 2}\nnobody={alone}\nold={old}")
