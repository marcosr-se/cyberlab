import base64, hashlib, json, os, random, sys, zlib
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
for d in ("files", "clean", "out"): os.makedirs(d)
R = random.SystemRandom(); S = lambda n: timedelta(seconds=n); NO = "N/A"
at = lambda t: t.strftime("%Y-%m-%d %H:%M:%S.%f UTC") if t else NO
def soft(t): return t + timedelta(microseconds=R.randint(1000, 999000))
kern = lambda: hex(0xffff000000000000 + (R.randint(0x8000, 0xdfff) << 32) + R.randint(0x1000, 0xfffffff) * 16)
used = {4, 0}
def new():
    while True:
        n = R.randint(150, 3000) * 4
        if n not in used: used.add(n); return n

day = datetime(2027, 9, R.choice([8, 9, 10, 15, 16, 17, 22, 23, 24])); boot = day + timedelta(hours=6, minutes=R.randint(2, 40)); taken = day + timedelta(hours=8, minutes=R.randint(5, 50), seconds=R.randint(0, 59))
user = "vera"; login = boot + S(R.randint(60, 300))
folder, bad = R.choice([("SoundTray", "soundtray.exe"), ("InkMonitor", "inkmonitor.exe"), ("DisplayFix", "displayfix.exe"), ("KeyLayout", "keylayout.exe")])
fake = R.choice(["svchost.exe", "lsass.exe", "services.exe"]); server = f"203.0.113.{R.randint(2, 250)}"
secret = "-".join([R.choice("amber silver copper violet golden".split()), R.choice("otter heron badger falcon beetle".split()), str(R.randint(100, 999))])
sysd = "C:\\Windows\\System32\\"; pf = "C:\\Program Files\\"

# The processes: pid, parent, name, path, command, session, start, end
P = []
def proc(name, parent, path=None, cmd=None, session=0, when=None, end=None, seen=True, pid=None):
    p = dict(pid=pid or new(), ppid=parent, name=name, path=path if path is not None else sysd + name, session=session, start=when, end=end, seen=seen); p["cmd"] = cmd or p["path"]; P.append(p); return p["pid"]
proc("System", 0, "", "", None, boot, pid=4); P[-1]["cmd"] = P[-1]["path"] = "-"
proc("Registry", 4, "", "", None, boot); P[-1]["cmd"] = P[-1]["path"] = "-"
smss = proc("smss.exe", 4, cmd="\\SystemRoot\\System32\\smss.exe", session=None, when=boot + S(1)); s0 = proc("smss.exe", smss, session=0, when=boot + S(4), end=boot + S(5), seen=False); s1 = proc("smss.exe", smss, session=1, when=boot + S(5), end=boot + S(6), seen=False)
csr = "%SystemRoot%\\system32\\csrss.exe ObjectDirectory=\\Windows SharedSection=1024,20480,768 Windows=On"
proc("csrss.exe", s0, cmd=csr, when=boot + S(4)); winit = proc("wininit.exe", s0, cmd="wininit.exe", when=boot + S(5)); proc("csrss.exe", s1, cmd=csr, session=1, when=boot + S(5)); wlog = proc("winlogon.exe", s1, cmd="winlogon.exe", session=1, when=boot + S(6))
serv = proc("services.exe", winit, when=boot + S(6)); proc("lsass.exe", winit, when=boot + S(6))
proc("fontdrvhost.exe", winit, cmd='"fontdrvhost.exe"', when=boot + S(6)); hosts = {}
G = [("DcomLaunch", "-k DcomLaunch -p"), ("RpcSs", "-k RPCSS -p"), ("Schedule", "-k netsvcs -p -s Schedule"), ("EventLog", "-k LocalServiceNetworkRestricted -p -s EventLog"), ("Dhcp", "-k LocalServiceNetworkRestricted -p -s Dhcp"), ("Dnscache", "-k NetworkService -p -s Dnscache"),
 ("LanmanWorkstation", "-k NetworkService -p -s LanmanWorkstation"), ("Themes", "-k netsvcs -p -s Themes"), ("BFE", "-k LocalServiceNoNetworkFirewall -p"), ("Winmgmt", "-k netsvcs -p -s Winmgmt"), ("LanmanServer", "-k netsvcs -p -s LanmanServer"), ("wuauserv", "-k netsvcs -p -s wuauserv")]
for n, k in G: hosts[n] = proc("svchost.exe", serv, cmd=f"C:\\Windows\\System32\\svchost.exe {k}", when=boot + S(R.randint(7, 40)))
spool = proc("spoolsv.exe", serv, when=boot + S(20)); indexer = proc("SearchIndexer.exe", serv, cmd=sysd + "SearchIndexer.exe /Embedding", when=boot + S(50))
B = proc(bad, serv, f"C:\\ProgramData\\{folder}\\{bad}", when=boot + S(R.randint(25, 45)), seen=False); X = proc(fake, B, f"C:\\ProgramData\\{folder}\\{fake}", when=boot + S(R.randint(60, 90)))
uinit = proc("userinit.exe", wlog, session=1, when=login, end=login + S(R.randint(20, 30)), seen=False); expl = proc("explorer.exe", uinit, "C:\\Windows\\explorer.exe", "C:\\Windows\\Explorer.EXE", 1, login + S(1))
task = proc("taskhostw.exe", hosts["Schedule"], cmd="taskhostw.exe {222A245B-E637-4AE9-A93F-A59CA119A75E}", session=1, when=login + S(3)); broker = proc("RuntimeBroker.exe", hosts["DcomLaunch"], cmd=sysd + "RuntimeBroker.exe -Embedding", session=1, when=login + S(9))
proc("svchost.exe", serv, cmd="C:\\Windows\\System32\\svchost.exe -k UnistackSvcGroup -s CDPUserSvc", session=1, when=login + S(4)); drive = proc("OneDrive.exe", expl, f"C:\\Users\\{user}\\AppData\\Local\\Microsoft\\OneDrive\\OneDrive.exe", f'"C:\\Users\\{user}\\AppData\\Local\\Microsoft\\OneDrive\\OneDrive.exe" /background', 1, login + S(25))
label = proc("labelprint.exe", expl, pf + "LabelPrint\\labelprint.exe", f'"{pf}LabelPrint\\labelprint.exe" /tray', 1, login + S(27))
outlook = proc("OUTLOOK.EXE", expl, pf + "Microsoft Office\\root\\Office16\\OUTLOOK.EXE", f'"{pf}Microsoft Office\\root\\Office16\\OUTLOOK.EXE"', 1, login + S(R.randint(60, 200)))
chrome = proc("chrome.exe", expl, pf + "Google\\Chrome\\Application\\chrome.exe", f'"{pf}Google\\Chrome\\Application\\chrome.exe"', 1, login + S(R.randint(210, 500)))
tabs = [proc("chrome.exe", chrome, pf + "Google\\Chrome\\Application\\chrome.exe", f'"{pf}Google\\Chrome\\Application\\chrome.exe" --type={k}', 1, login + S(R.randint(501, 900))) for k in ("utility", "renderer", "renderer", "renderer")]
excel = proc("EXCEL.EXE", expl, pf + "Microsoft Office\\root\\Office16\\EXCEL.EXE", f'"{pf}Microsoft Office\\root\\Office16\\EXCEL.EXE" "C:\\Users\\{user}\\Documents\\stock.xlsx"', 1, login + S(R.randint(1000, 1800)))
proc("notepad.exe", expl, session=1, when=login + S(R.randint(900, 1500)), end=login + S(R.randint(1600, 2400)), seen=False); proc("consent.exe", hosts["Schedule"], session=1, when=taken - S(150), end=taken - S(140), seen=False)
ps = proc("powershell.exe", expl, sysd + "WindowsPowerShell\\v1.0\\powershell.exe", f'"{sysd}WindowsPowerShell\\v1.0\\powershell.exe"', 1, taken - S(138)); proc("conhost.exe", ps, cmd=f"\\??\\{sysd}conhost.exe 0x4", session=1, when=taken - S(138))
proc("winpmem_mini_x64.exe", ps, "F:\\tools\\winpmem_mini_x64.exe", '"F:\\tools\\winpmem_mini_x64.exe" F:\\memory.raw', 1, taken - S(3))
P.sort(key=lambda p: (p["start"], p["pid"] != 4))
for p in P: p["at"] = soft(p["start"]) if p["pid"] != 4 else p["start"]; p["off"] = kern(); p["th"] = 0 if p["end"] else R.randint(1, 40)
row = lambda p: [p["pid"], p["ppid"], p["name"][:14], p["off"], p["th"], "-", NO if p["session"] is None else p["session"], False, at(p["at"]), at(soft(p["end"]) if p["end"] else None)]
H = ["PID", "PPID", "ImageFileName", "Offset(V)", "Threads", "Handles", "SessionId", "Wow64", "CreateTime", "ExitTime"]; live = [p for p in P if p["seen"]]; C = {}
def plug(name, head, rows): C[name] = {"head": head, "rows": rows}
plug("windows.pslist", H + ["File output"], [[0, row(p) + ["Disabled"]] for p in live])
scan = P[:]; R.shuffle(scan); plug("windows.psscan", H + ["File output"], [[0, row(p) + ["Disabled"]] for p in scan])
ids = {p["pid"] for p in live}; T = []
def tree(p, d):
    path = p["path"]; T.append([d, row(p) + ["-" if path == "-" else path.replace("C:", "\\Device\\HarddiskVolume3").replace("F:", "\\Device\\HarddiskVolume5"), p["cmd"], path]])
    for c in live:
        if c["ppid"] == p["pid"]: tree(c, d + 1)
for p in live:
    if p["ppid"] not in ids: tree(p, 0)
plug("windows.pstree", H + ["Audit", "Cmd", "Path"], T); plug("windows.cmdline", ["PID", "Process", "Args"], [[0, [p["pid"], p["name"][:14], p["cmd"]]] for p in live])

# Conversations
me = f"10.13.10.{R.randint(20, 200)}"; N = []; owner = {p["pid"]: p["name"][:14] for p in P}
def net(proto, port, far, fport, state, pid, when, local=None): N.append([0, [kern(), proto, local or me, port, far, fport, state, pid, owner[pid], at(soft(when))]])
high = lambda: R.randint(49700, 65000); web = lambda: f"198.51.100.{R.randint(2, 250)}"
for port, pid in [(135, hosts["RpcSs"]), (445, 4), (49664, winit), (49665, hosts["EventLog"]), (49666, hosts["Schedule"])]: net("TCPv4", port, "0.0.0.0", 0, "LISTENING", pid, boot + S(R.randint(8, 40)), "0.0.0.0")
for pid in (hosts["Dnscache"], hosts["Dhcp"]): net("UDPv4", R.choice([5353, 5355, 68, 500]), "*", 0, "", pid, boot + S(40), "0.0.0.0")
for pid, n in [(chrome, 1), (tabs[0], 6), (outlook, 2), (drive, 1), (hosts["wuauserv"], 1)]:
    for _ in range(n): net("TCPv4", high(), web(), 443, R.choice(["ESTABLISHED", "ESTABLISHED", "CLOSE_WAIT", "CLOSED"]), pid, taken - S(R.randint(20, 3000)))
net("TCPv4", high(), "10.13.10.5", 445, "ESTABLISHED", 4, taken - S(900)); net("TCPv4", high(), server, 443, "ESTABLISHED", B, taken - S(R.randint(5, 55))); net("TCPv4", high(), server, 443, "CLOSED", B, taken - S(R.randint(62, 115)))
R.shuffle(N)
mine = [n for n in N if n[1][7] == B]; N = [n for n in N if n[1][7] != B]
for n in mine: N.insert(R.randint(9, len(N)), n)          # not among the first ones, which the lesson shows
plug("windows.netscan", ["Offset", "Proto", "LocalAddr", "LocalPort", "ForeignAddr", "ForeignPort", "State", "PID", "Owner", "Created"], N)

# Services
svc, show = R.choice([("DspSyncSvc", "Display Synchronisation Service"), ("AudCacheSvc", "Audio Cache Service"), ("InkHostSvc", "Ink Host Service"), ("PrnQueueSvc", "Printer Queue Helper")]); V = []; order = R.sample(range(30, 700), 40)
dll = {"DcomLaunch": "rpcss.dll", "RpcSs": "rpcss.dll", "Schedule": "schedsvc.dll", "EventLog": "wevtsvc.dll", "Dhcp": "dhcpcore.dll", "Dnscache": "dnsrslvr.dll", "LanmanWorkstation": "wkssvc.dll", "Themes": "themeservice.dll", "BFE": "bfe.dll", "Winmgmt": "wbem\\WMIsvc.dll", "LanmanServer": "srvsvc.dll", "wuauserv": "wuaueng.dll"}
full = {"DcomLaunch": "DCOM Server Process Launcher", "RpcSs": "Remote Procedure Call (RPC)", "Schedule": "Task Scheduler", "EventLog": "Windows Event Log", "Dhcp": "DHCP Client", "Dnscache": "DNS Client", "LanmanWorkstation": "Workstation", "Themes": "Themes", "BFE": "Base Filtering Engine", "Winmgmt": "Windows Management Instrumentation", "LanmanServer": "Server", "wuauserv": "Windows Update"}
def sv(name, disp, pid, binary, d="-", start="SERVICE_AUTO_START", kind="SERVICE_WIN32_SHARE_PROCESS"): V.append([0, [hex(0x1f0000000000 + R.randint(0x100000, 0xfffffff) * 16), order.pop(), pid or NO, start, "SERVICE_RUNNING" if pid else "SERVICE_STOPPED", kind, name, disp, binary if pid else "-", binary, d]])
own = "SERVICE_WIN32_OWN_PROCESS"
for n, k in G: sv(n, full[n], hosts[n], "C:\\Windows\\system32\\svchost.exe " + k.split(" -s")[0], "%SystemRoot%\\system32\\" + dll[n])
sv("Spooler", "Print Spooler", spool, sysd + "spoolsv.exe", kind=own); sv("WSearch", "Windows Search", indexer, "C:\\Windows\\system32\\SearchIndexer.exe /Embedding", kind=own); sv("gupdate", "Google Update Service (gupdate)", None, '"C:\\Program Files (x86)\\Google\\Update\\GoogleUpdate.exe" /svc', kind=own)
sv("LabelPrintSvc", "LabelPrint Printer Watcher", None, f'"{pf}LabelPrint\\watcher.exe"', kind=own, start="SERVICE_DEMAND_START"); sv(svc, show, B, f"C:\\ProgramData\\{folder}\\{bad}", kind=own); sv("Fax", "Fax", None, "C:\\Windows\\system32\\fxssvc.exe", kind=own, start="SERVICE_DEMAND_START")
R.shuffle(V); mine = next(v for v in V if v[1][6] == svc); V.remove(mine); V.insert(R.randint(7, len(V)), mine)
plug("windows.svcscan", ["Offset", "Order", "PID", "Start", "State", "Type", "Name", "Display", "Binary", "Binary (Registry)", "Dll"], V)

# The texts of the family: three stay, the rest changes. Each clean program has one of the three by chance
marks = [R.choice(["tray-single-instance", "only-one-tray-here", "one-copy-is-enough"]), R.choice(["host=%s;user=%s;idle=%d", "pc=%s&who=%s&awake=%d", "node:%s|name:%s|up:%d"]), R.choice(["X-Client-Ticket: ", "X-Session-Parcel: ", "X-Delivery-Note: "])]
stub = ["!This program cannot be run in DOS mode.", "KERNEL32.dll", "GetProcAddress", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"]
def noise(n): return bytes(0 if i % 7 == 0 else R.randint(128, 255) if i % 3 else R.randint(1, 255) for i in range(n))
def program(texts, big=2600):
    b = bytes.fromhex("4d5a90000300000004000000ffff0000b800000000000000400000000000000000000000000000000000000000000000000000000000000000000000e8000000") + stub[0].encode() + b"\r\r\n$\0"
    for t in [*stub[1:], *texts]: b += noise(R.randint(big // 8, big // 3)) + b"\0" + t.encode() + b"\0"
    return b + noise(big)
def build(): return f"build {R.randint(1, 5)}.{R.randint(0, 30)}.{R.randint(100, 999)} release"
def mixed(*x): x = [*marks, *x]; R.shuffle(x); return x
fb, fx = program(mixed(build(), f"https://{server}/in")), program(mixed(build(), f"https://203.0.113.{R.randint(2, 250)}/ask")); inside = program(mixed(build(), f"C:\\Users\\{user}\\Documents"))
one, two = R.sample([fb, fx], 2); open("files/one.bin", "wb").write(one); open("files/two.bin", "wb").write(two); m = marks[:]; R.shuffle(m)
for n, x, own_ in zip(["labelprint.exe", "updater.exe", "clocktray.exe"], m, ["LabelPrint 5.2 (c) 2024", "Checking for a new version...", "Clock for the tray, by a neighbour"]): open(f"clean/{n}", "wb").write(program([own_, x, build()]))
fams = R.sample(["GreyMoth", "TinHarbour", "SlowRiver", "PaperCrane", "GlassOwl", "RustyKey", "ColdLemon", "NightFerry", "WoodenFox"], 6); fam = fams[0]; K = [(hashlib.sha256(fx).hexdigest(), fam, "2027-08")]
K += [(hashlib.sha256(os.urandom(16)).hexdigest(), R.choice(fams), f"2027-0{R.randint(1, 8)}") for _ in range(R.randint(80, 120))]; R.shuffle(K); open("known.csv", "w").write("sha256,family,first_seen\n" + "".join(",".join(k) + "\n" for k in K))

# Memory that can be written and executed, without a file. Four compile while they run, and one is a whole program
victim = R.choice([expl, broker, drive, task]); M = []; user_ = lambda: 0x10000000000 + R.randint(0x1000, 0xfffffff) * 0x10000
JIT = [("48895c240857 4883ec20", ["mov\tqword ptr [rsp + 8], rbx", "push\trdi", "sub\trsp, 0x20"], [0, 5, 6]), ("4883ec28 90", ["sub\trsp, 0x28", "nop\t"], [0, 4]), ("554889e5 4883ec10", ["push\trbp", "mov\trbp, rsp", "sub\trsp, 0x10"], [0, 1, 4])]
def region(pid, data, dis, where, note=NO):
    base = user_(); size = len(data); size += -size % 4096; data += b"\0" * (size - len(data)); h = "\n" + "\n".join(" ".join(f"{x:02x}" for x in data[i:i + 16]) + " " + "".join(chr(x) if 32 <= x <= 126 else "." for x in data[i:i + 16]) for i in range(0, 64, 16))
    M.append([0, [pid, owner[pid], hex(base), hex(base + size - 1), "VadS", "PAGE_EXECUTE_READWRITE", size // 4096, 1, "Disabled", note, h, "".join(f"\n{base + w:#x}:\t{d}" for w, d in zip(where, dis))], base64.b64encode(data).decode()]); return base
for pid in (label, ps, *R.sample(tabs[1:], 2)):
    code, dis, where = R.choice(JIT); code = bytes.fromhex(code.replace(" ", "")); region(pid, code + noise(R.randint(4500, 9000)), dis, where, "Function prologue" if code[:2] == b"\x55\x48" else NO)
region(victim, inside, ["pop\tr10", "nop\t", "add\tbyte ptr [rbx], al", "add\tbyte ptr [rax], al"], [0, 2, 3, 5], "MZ header"); M.sort(key=lambda r: [p["pid"] for p in live].index(r[1][0]))
plug("windows.malware.malfind", ["PID", "Process", "Start VPN", "End VPN", "Tag", "Protection", "CommitCharge", "PrivateMemory", "File output", "Notes", "Hexdump", "Disasm"], M)

D = []; bases = {n: 0x7ff800000000 + R.randint(0x1000, 0xffff) * 0x10000 for n in ("ntdll.dll", "KERNEL32.DLL", "KERNELBASE.dll", "msvcrt.dll", "USER32.dll", "ADVAPI32.dll", "WS2_32.dll", "clr.dll", "SHELL32.dll")}
for p in live:
    if p["path"] == "-": continue
    libs = ["ntdll.dll", "KERNEL32.DLL", "KERNELBASE.dll"] + [x for x in ("msvcrt.dll", "USER32.dll", "ADVAPI32.dll", "SHELL32.dll") if R.random() < .6] + (["clr.dll"] if p["pid"] in (label, ps) else [])
    if p["name"] == "smss.exe": libs = libs[:1]
    D.append([0, [p["pid"], p["name"][:14], hex(0x7ff600000000 + R.randint(0x1000, 0xffff) * 0x10000), hex(R.randint(16, 900) * 4096), p["path"].split("\\")[-1], p["path"], "-", at(p["at"]), "Disabled"]])
    for l in libs: D.append([0, [p["pid"], p["name"][:14], hex(bases[l]), hex((len(l) * 37 + 100) * 4096), l, ("C:\\Windows\\Microsoft.NET\\Framework64\\v4.0.30319\\" if l == "clr.dll" else "C:\\Windows\\SYSTEM32\\") + l, "-", at(p["at"]), "Disabled"]])
plug("windows.dlllist", ["PID", "Process", "Base", "Size", "Name", "Path", "LoadCount", "LoadTime", "File output"], D)
base = hex(0xfffff80000000000 + R.randint(0x1000, 0xfffff) * 0x100000)[:18]
plug("windows.info", ["Variable", "Value"], [[0, list(x)] for x in [("Kernel Base", base), ("DTB", "0x1ad000"), ("Symbols", "file:///usr/share/volatility3/symbols/windows/ntkrnlmp.pdb/" + hashlib.md5(b"lamp").hexdigest().upper() + "-1.json.xz"), ("Is64Bit", "True"), ("IsPAE", "False"), ("layer_name", "0 WindowsIntel32e"), ("memory_layer", "1 FileLayer"),
 ("KdVersionBlock", hex(int(base, 16) + 0xc0a9a0)), ("Major/Minor", "15.22621"), ("MachineType", "34404"), ("KeNumberProcessors", "8"), ("SystemTime", f"{taken:%Y-%m-%d %H:%M:%S}+00:00"), ("NtSystemRoot", "C:\\Windows"), ("NtProductType", "NtProductWinNt"), ("NtMajorVersion", "10"), ("NtMinorVersion", "0")]])

# The memory itself: noise, texts, and what was open. At the end, compressed, what vol reads
wide = lambda t: t.encode("utf-16-le") + b"\0\0"; plain = lambda t: t.encode() + b"\0"
bits = [plain(f"https://{server}/in?file={R.choice(['orders', 'customers', 'salaries', 'suppliers'])}.zip&part={i}&password={secret}") for i in (R.randint(2, 6), R.randint(7, 11))]
bits += [plain(f"https://{h}.example/{p}") for h in ("news", "maps", "mail.lantern", "panel.lantern", "weather") for p in ("", "index.html", "style.css", "help?topic=password")] + [plain(f"\\\\FILES\\office\\{n}") for n in ("stock.xlsx", "opening-hours.docx", "logo.png")]
bits += [wide(t) for t in (f"C:\\Users\\{user}\\Documents\\stock.xlsx", "Good morning, Ada. Can you look at my computer? It is slow", R.choice(["is a free usb stick safe", "found a usb stick what is on it", "usb stick from the fair does nothing"]), "price of a lamp shade", "Lantern: orders of today")] + [fb, fx, inside]
R.shuffle(bits); raw = b"".join(noise(R.randint(15000, 45000)) + b"\0" * (R.randint(2, 40) * 2) + b for b in bits); raw += b"\0" * (len(raw) % 2)
z = zlib.compress(json.dumps(C).encode(), 9); open("memory.raw", "wb").write(raw + z + len(z).to_bytes(8, "big") + b"LANTERN1")
open("README.txt", "w").write(f"""Computer: PC-{user.upper()}. Memory taken by Ada, {taken:%Y-%m-%d} at {taken:%H:%M} UTC, with winpmem, to a new disk.
Then the computer was disconnected from the network, and it is still on.
SHA-256 of memory.raw: {hashlib.sha256(open('memory.raw', 'rb').read()).hexdigest()}
files/     two programs that Ada copied from the disk afterwards, from a folder that nobody knew
clean/     three good programs, to try your rule
known.csv  hashes of bad programs, shared by the companies of the sector
""")
print(f"impostor={X}\nhidden={bad}\ntalks={server}\nsecret={secret}\nservice={svc}\nregion={victim}\nfamily={fam}")
