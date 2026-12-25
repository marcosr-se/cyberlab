import base64, json, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); today, monday = datetime(2027, 10, 12), datetime(2027, 10, 11)
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
hexa = lambda n: "%0*X" % (n, R.getrandbits(4 * n)); sec = lambda a, b=None: timedelta(seconds=R.uniform(a, b or a))
victim, second, it = R.sample("tom nina mia vera omar hugo sara iker lena paul".split(), 3)
pcs = {u: f"PC-{n:02d}" for u, n in zip((victim, second, it), R.sample(range(11, 60), 3))}
nums = R.sample(range(2, 250), 40); ip = lambda net: f"{net}.{nums.pop()}"
inside = {u: ip("10.13.10") for u in pcs}; domain = "S-1-5-21-" + "-".join(str(R.randint(10**9, 2 * 10**9)) for _ in range(3)); sid = {u: f"{domain}-{1100 + i * 7 + R.randint(1, 6)}" for i, u in enumerate(pcs)}
machine = {u: hexa(8) for u in pcs}

# The chain
doc = R.choice(["delivery-note", "price-list", "invoice", "transport-order"]) + f"-{R.randint(1000, 9999)}.docm"
script = R.choice(["fontcheck", "pagefix", "lightbox", "docview", "tablefit"]) + f"{R.randint(2, 99)}.js"
name, exe = R.choice([("AudioHelper", "audiohlp.exe"), ("PrintAssist", "prnassist.exe"), ("NoteSync", "notesync.exe"), ("ColorProfile", "colorprof.exe"), ("KeyboardTips", "kbtips.exe")])
from_, talk = R.sample(["cold-harbor", "paper-lantern", "north-quay", "grey-pier", "slow-river", "blue-mast"], 2); from_ += f"{R.randint(2, 99)}.example"; talk += f"{R.randint(2, 99)}.example"
ip1, ip2 = ip("203.0.113"), ip("198.51.100")

S32 = "C:\\Windows\\System32\\"; OFFICE = "C:\\Program Files\\Microsoft Office\\root\\Office16\\"; EDGE = "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe"; PS = S32 + "WindowsPowerShell\\v1.0\\powershell.exe"
hashes = {}; digest = lambda image: "SHA256=" + hashes.setdefault(image.lower(), hexa(64))
code = lambda text: base64.b64encode(text.encode("utf-16-le")).decode()
SITES = [("www.lantern.example", "192.0.2.10"), ("news.example", "192.0.2.61"), ("weather.example", "192.0.2.73"), ("glass-fair.example", "192.0.2.88"), ("canteen-porto.example", "192.0.2.94"), ("maps.example", "192.0.2.101"), ("bank.example", "192.0.2.140")]
OFFICE365 = ("outlook.office365.com", "192.0.2.200"); UPDATE = [("settings-win.data.microsoft.com", "192.0.2.210"), ("ctldl.windowsupdate.com", "192.0.2.211"), ("v10.events.data.microsoft.com", "192.0.2.212")]

def make(day):
    sysmon, security, system, power, marks = [], [], [], [], []
    stamp = lambda t: t.strftime("%Y-%m-%d %H:%M:%S.") + f"{t.microsecond // 1000:03d}"
    def note(t, u, number, **more): e = {"EventID": number, "Computer": pcs[u], "UtcTime": stamp(t), **more}; sysmon.append(e); return e
    class Proc:
        def __init__(self, t, u, image, command=None, parent=None, user=None, load=()):
            self.t, self.u, self.image = t, u, image; self.pid = R.randrange(600, 19000, 4); self.command = command or image; self.user = user or f"LANTERN\\{u}"
            s = "%08X" % int(t.timestamp()); self.guid = f"{{{machine[u]}-{s[4:]}-{s[:4]}-{hexa(4)}-{hexa(12)}}}"
            p = parent; self.event = note(t, u, 1, ProcessGuid=self.guid, ProcessId=self.pid, Image=image, CommandLine=self.command, User=self.user, Hashes=digest(image),
                 ParentProcessGuid=p.guid if p else "{00000000-0000-0000-0000-000000000000}", ParentProcessId=p.pid if p else 4, ParentImage=p.image if p else "System", ParentCommandLine=p.command if p else "-")
            security.append({"EventID": 4688, "Computer": pcs[u], "TimeCreated": stamp(t)[:19], "SubjectUserName": self.user.split("\\")[-1] if "AUTHORITY" not in self.user else pcs[u] + "$", "NewProcessId": hex(self.pid), "NewProcessName": image, "CommandLine": self.command, "ProcessId": hex(p.pid) if p else "0x4", "ParentProcessName": p.image if p else ""})
            for dll in R.sample(["ntdll.dll", "kernel32.dll", "KernelBase.dll", "user32.dll", "advapi32.dll", "ws2_32.dll", "crypt32.dll"], R.randint(2, 4)): self.loads(S32 + dll)
            for dll in load: self.loads(dll)
        def who(self): return dict(ProcessGuid=self.guid, ProcessId=self.pid, Image=self.image)
        def loads(self, dll, signed=True): return note(self.t + sec(.01, .3), self.u, 7, **self.who(), ImageLoaded=dll, Hashes=digest(dll), Signed="true" if signed else "false", Signature="Microsoft Windows" if signed else "-", SignatureStatus="Valid" if signed else "Unavailable")
        def file(self, t, path): return note(t, self.u, 11, **self.who(), TargetFilename=path, CreationUtcTime=stamp(t))
        def reg(self, t, key, value): return note(t, self.u, 13, EventType="SetValue", **self.who(), TargetObject=key, Details=value)
        def ask(self, t, site): return note(t, self.u, 22, **self.who(), QueryName=site[0], QueryStatus="0", QueryResults=f"::ffff:{site[1]};")
        def net(self, t, site, port=443): return note(t, self.u, 3, **self.who(), User=self.user, Protocol="tcp", Initiated="true", SourceIp=inside[self.u], SourcePort=R.randint(49700, 65000), DestinationIp=site[1], DestinationHostname="-", DestinationPort=port)
        def visit(self, t, site): self.ask(t, site); return self.net(t + sec(.05, .4), site)
        def shell(self, t, text): power.append({"EventID": 4104, "Computer": pcs[self.u], "TimeCreated": stamp(t)[:19], "ProcessId": self.pid, "MessageNumber": 1, "MessageTotal": 1, "ScriptBlockText": text, "ScriptBlockId": f"{hexa(8)}-{hexa(4)}-{hexa(4)}-{hexa(4)}-{hexa(12)}".lower()})
    SYS = "NT AUTHORITY\\SYSTEM"; h = lambda x, m=0: day + timedelta(hours=x, minutes=m)
    for u in pcs:
        home = f"C:\\Users\\{u}\\"; run = f"HKU\\{sid[u]}\\Software\\Microsoft\\Windows\\CurrentVersion\\"; t = h(7, R.randint(35, 55)) + sec(0, 50)
        P = lambda after, image, command=None, parent=None, user=None, load=(): Proc(t + sec(after), u, image, command, parent, user, load)
        top = P(0, S32 + "smss.exe", "\\SystemRoot\\System32\\smss.exe", None, SYS); s0 = P(2, S32 + "smss.exe", "\\SystemRoot\\System32\\smss.exe 000000d8 00000084", top, SYS)
        P(2.3, S32 + "csrss.exe", None, s0, SYS); init = P(2.6, S32 + "wininit.exe", "wininit.exe", s0, SYS); s1 = P(2.7, S32 + "smss.exe", "\\SystemRoot\\System32\\smss.exe 000000ec 00000084", top, SYS)
        P(3, S32 + "csrss.exe", None, s1, SYS); logon = P(3.2, S32 + "winlogon.exe", "winlogon.exe", s1, SYS); services = P(3.5, S32 + "services.exe", None, init, SYS); P(3.6, S32 + "lsass.exe", None, init, SYS)
        svc = {}
        for i, (k, s, a) in enumerate([("DcomLaunch", "", SYS), ("RPCSS", "", "NT AUTHORITY\\NETWORK SERVICE"), ("netsvcs", "Schedule", SYS), ("netsvcs", "ProfSvc", SYS), ("netsvcs", "Themes", SYS), ("netsvcs", "Winmgmt", SYS), ("netsvcs", "wuauserv", SYS), ("LocalServiceNetworkRestricted", "Dhcp", "NT AUTHORITY\\LOCAL SERVICE"),
             ("LocalServiceNetworkRestricted", "EventLog", "NT AUTHORITY\\LOCAL SERVICE"), ("NetworkService", "Dnscache", "NT AUTHORITY\\NETWORK SERVICE"), ("NetworkService", "CryptSvc", "NT AUTHORITY\\NETWORK SERVICE"), ("LocalService", "nsi", "NT AUTHORITY\\LOCAL SERVICE")]):
            svc[s or k] = P(4 + i * .3, S32 + "svchost.exe", f"C:\\Windows\\system32\\svchost.exe -k {k} -p" + (f" -s {s}" if s else ""), services, a)
        P(9, S32 + "spoolsv.exe", None, services, SYS); agent = P(10, "C:\\Program Files\\Lantern Agent\\agent.exe", '"C:\\Program Files\\Lantern Agent\\agent.exe" --service', services, SYS)
        def session(after, logon):  # somebody logs in: winlogon, userinit, explorer
            ui = P(after, S32 + "userinit.exe", None, logon); ex = P(after + 1, "C:\\Windows\\explorer.exe", "C:\\Windows\\Explorer.EXE", ui); P(after + 6, S32 + "taskhostw.exe", "taskhostw.exe {222A245B-E637-4AE9-A93F-A59CA119A75E}", svc["Schedule"])
            for k in range(3): P(after + 8 + k, S32 + "RuntimeBroker.exe", S32 + "RuntimeBroker.exe -Embedding", svc["DcomLaunch"])
            return ex
        ex = session(R.uniform(60, 200), logon); start = (ex.t - t).total_seconds()
        browser = P(start + 40, EDGE, f'"{EDGE}" --no-startup-window --win-session-start', ex); mail = P(start + 70, OFFICE + "OUTLOOK.EXE", f'"{OFFICE}OUTLOOK.EXE"', ex)
        browser.reg(browser.t + sec(5), run + "Run\\MicrosoftEdgeAutoLaunch_" + machine[u] * 4, f'"{EDGE}" --no-startup-window --win-session-start')
        desk = lambda w: (ex, browser, mail)
        if u == victim:                                      # goes to lunch, and logs in again: everything is new
            b = (h(13, R.randint(50, 57)) + sec(0, 50) - t).total_seconds(); s2 = P(b - 9, S32 + "smss.exe", "\\SystemRoot\\System32\\smss.exe 000000f4 00000084", top, SYS); P(b - 8.7, S32 + "csrss.exe", None, s2, SYS)
            ex2 = session(b, P(b - 8.5, S32 + "winlogon.exe", "winlogon.exe", s2, SYS)); browser2 = P(b + 40, EDGE, f'"{EDGE}" --no-startup-window --win-session-start', ex2); mail2 = P(b + 70, OFFICE + "OUTLOOK.EXE", f'"{OFFICE}OUTLOOK.EXE"', ex2)
            desk = lambda w: (ex, browser, mail) if w < h(13) else (ex2, browser2, mail2) if w > h(14) else None
        for _ in range(R.randint(70, 95)): w = h(8, 30) + sec(0, 8.4 * 3600); d = desk(w); d and Proc(w, u, EDGE, f'"{EDGE}" --type={R.choice(["renderer", "utility", "gpu-process"])} --lang=en', d[1]) and d[1].visit(w + sec(1, 9), R.choice(SITES))
        for _ in range(R.randint(90, 120)): w = h(8, 30) + sec(0, 8.4 * 3600); d = desk(w); d and d[1].visit(w, R.choice(SITES))
        for k in range(100): w = h(8, 25) + sec(k * 300, k * 300 + 60); d = desk(w); d and d[2].visit(w, OFFICE365)
        for _ in range(35): svc["wuauserv"].visit(h(8) + sec(0, 9 * 3600), R.choice(UPDATE))
        for _ in range(130): w = R.choice(["notepad.exe", "EXCEL.EXE", "WINWORD.EXE", "msedge.exe"]); svc["Schedule"].reg(h(8, 10) + sec(0, 8.8 * 3600), f"HKLM\\System\\CurrentControlSet\\Services\\bam\\State\\UserSettings\\{sid[u]}\\\\Device\\HarddiskVolume3\\...\\{w}", "Binary Data")
        for _ in range(45): ex.reg(h(8, 30) + sec(0, 4 * 3600), run + f"Explorer\\RecentDocs\\.{R.choice(['docx', 'xlsx', 'pdf', 'png'])}\\{R.randint(0, 40)}", "Binary Data")
        for _ in range(40): x = R.choice([(S32 + "backgroundTaskHost.exe", '"C:\\Windows\\system32\\backgroundTaskHost.exe" -ServerName:App.AppX'), (S32 + "dllhost.exe", "C:\\Windows\\system32\\DllHost.exe /Processid:{AB8902B4-09CA-4BB6-B78D-A8F59079A8D5}"), (S32 + "RuntimeBroker.exe", S32 + "RuntimeBroker.exe -Embedding")]); Proc(h(8, 10) + sec(0, 8.8 * 3600), u, x[0], x[1], svc["DcomLaunch"])
        for k in range(9): e = Proc(h(8 + k, 12) + sec(0, 50), u, "C:\\Program Files (x86)\\Microsoft\\EdgeUpdate\\MicrosoftEdgeUpdate.exe", '"C:\\Program Files (x86)\\Microsoft\\EdgeUpdate\\MicrosoftEdgeUpdate.exe" /ua /installsource scheduler', svc["Schedule"], SYS)
        # People who write, count and look
        for _ in range(R.randint(16, 24)):
            w = h(8, 40) + sec(0, 8 * 3600)
            if not desk(w): continue
            shell, _, box = desk(w); app = R.choice(["WINWORD.EXE", "EXCEL.EXE", "notepad.exe"]); f = R.choice(["minutes", "stock", "customers", "letter", "prices", "shelves"]) + f"-{R.randint(1, 40)}"
            if app == "notepad.exe": Proc(w, u, S32 + app, f'"{S32}notepad.exe" {home}Documents\\{f}.txt', shell); continue
            ext = "docx" if app[0] == "W" else "xlsx"; mailed = R.random() < .35; where = f"{home}AppData\\Local\\Microsoft\\Windows\\INetCache\\Content.Outlook\\{hexa(8)}\\" if mailed else home + "Documents\\"
            if mailed: box.file(w - sec(2, 9), where + f"{f}.{ext}")
            a = Proc(w, u, OFFICE + app, f'"{OFFICE}{app}" /n "{where}{f}.{ext}"', box if mailed else shell, load=["C:\\Program Files\\Common Files\\Microsoft Shared\\VBA\\VBA7.1\\VBE7.DLL"] if app[0] == "E" and R.random() < .3 else [])
            a.file(w + sec(60, 600), where + f"~${f[2:]}.{ext}")
            if R.random() < .4: b = Proc(w + sec(30, 400), u, EDGE, f'"{EDGE}" --single-argument https://{R.choice(SITES)[0]}/', a)      # a link inside a document
        # PowerShell with a reason
        for k in range(4):
            text = "Get-Service | Where-Object Status -eq 'Stopped' | Measure-Object"; w = h(8 + 2 * k, 45) + sec(0, 200); a = Proc(w, u, PS, f"powershell.exe -NoProfile -EncodedCommand {code(text)}", agent, SYS); a.shell(w + sec(1), text); a.file(w + sec(.5), f"C:\\Windows\\Temp\\__PSScriptPolicyTest_{hexa(8).lower()}.{hexa(3).lower()}.ps1")
        if u == it:
            for _ in range(R.randint(8, 13)):
                w = h(9) + sec(0, 7.5 * 3600); a = Proc(w, u, PS, f'"{PS}"', ex); a.file(w + sec(.5), f"{home}AppData\\Local\\Temp\\__PSScriptPolicyTest_{hexa(8).lower()}.{hexa(3).lower()}.ps1")
                for k in range(R.randint(1, 4)): a.shell(w + sec(20 * k + 5), R.choice(["Get-ChildItem C:\\ProgramData", "Get-Content C:\\Windows\\System32\\drivers\\etc\\hosts", "Get-Service Spooler", "Import-Csv computers.csv | Sort-Object Name", "Get-WinEvent -FilterHashtable @{ LogName='System'; Id=7045 }"]))
            ed = Proc(h(9, 5) + sec(0, 200), u, home + "AppData\\Local\\Programs\\Microsoft VS Code\\Code.exe", f'"{home}AppData\\Local\\Programs\\Microsoft VS Code\\Code.exe"', ex)
            for _ in range(12): ed.visit(ed.t + sec(10, 7 * 3600), ("update.code.visualstudio.com", "192.0.2.220"))
        # Things that start by themselves, with permission
        task = lambda w, user, title, command: security.append({"EventID": 4698, "Computer": pcs[u], "TimeCreated": stamp(w)[:19], "SubjectUserName": user, "TaskName": title, "TaskContent": f"<Task version=\"1.2\"><Triggers><CalendarTrigger /></Triggers><Actions><Exec><Command>{command}</Command></Exec></Actions></Task>"})
        task(h(8, R.randint(10, 50)), pcs[u] + "$", "\\MicrosoftEdgeUpdateTaskMachineCore", "C:\\Program Files (x86)\\Microsoft\\EdgeUpdate\\MicrosoftEdgeUpdate.exe")
        if u == it: task(h(11, R.randint(1, 50)), it, "\\Lantern inventory", "C:\\Program Files\\Lantern Agent\\inventory.exe")
        if u == second:
            system.append({"EventID": 7045, "Computer": pcs[u], "TimeCreated": stamp(h(10, R.randint(1, 50)))[:19], "ServiceName": "Label Printer Service", "ImagePath": "\"C:\\Program Files\\LabelPrinter\\lpsvc.exe\"", "ServiceType": "user mode service", "StartType": "auto start", "AccountName": "LocalSystem"})
            ins = Proc(h(9, 20) + sec(0, 500), u, "C:\\Program Files\\Microsoft OneDrive\\OneDriveSetup.exe", '"C:\\Program Files\\Microsoft OneDrive\\OneDriveSetup.exe" /update', svc["Schedule"]); ins.reg(ins.t + sec(20), run + "Run\\OneDrive", '"C:\\Program Files\\Microsoft OneDrive\\OneDrive.exe" /background')
        if day != today or u == it: continue
        # The email, in two computers. Only one of them opens it
        w = h(9, R.randint(8, 40)) + sec(0, 50); box = f"{home}AppData\\Local\\Microsoft\\Windows\\INetCache\\Content.Outlook\\{hexa(8)}\\"
        if u == second: mail.file(w + sec(200, 900), box + doc); continue
        mail.file(w, box + doc); word = Proc(w + sec(3), u, OFFICE + "WINWORD.EXE", f'"{OFFICE}WINWORD.EXE" /n "{box}{doc}"', mail, load=["C:\\Program Files\\Common Files\\Microsoft Shared\\VBA\\VBA7.1\\VBE7.DLL"])
        w = word.t + sec(25, 70); js = f"{home}AppData\\Local\\Temp\\{script}"; word.file(w, js); ws = Proc(w + sec(1), u, S32 + "wscript.exe", f'"{S32}wscript.exe" "{js}"', word)
        text = f"Write-Output 'The next piece comes from {from_}'  # harmless text for a lesson"; shell = Proc(ws.t + sec(2, 5), u, PS, f"powershell.exe -NoProfile -WindowStyle Hidden -EncodedCommand {code(text)}", ws)
        w = shell.t; shell.file(w + sec(.5), f"{home}AppData\\Local\\Temp\\__PSScriptPolicyTest_{hexa(8).lower()}.{hexa(3).lower()}.ps1"); shell.shell(w + sec(1), text); shell.ask(w + sec(2), (from_, ip1)); n1 = shell.net(w + sec(2.4), (from_, ip1))
        full = f"{home}AppData\\Roaming\\{name}\\{exe}"; shell.file(w + sec(6, 9), full); r1 = shell.reg(w + sec(10, 14), run + f"Run\\{name}", full)
        bad = Proc(ex2.t + sec(15, 25), u, full, f'"{full}"', ex2); bad.loads(full, signed=False)
        k = bad.t + sec(4); n2 = None
        while k < h(17): e = bad.visit(k, (talk, ip2)); n2 = n2 or e; k += sec(290, 310)
        ask = bad.t + sec(2000, 5000); c = Proc(ask, u, S32 + "cmd.exe", "cmd.exe /c whoami", bad); Proc(ask + sec(.2), u, S32 + "whoami.exe", "whoami", c)
        marks = [(ws.event, "Word starts a script"), (shell.event, "the script starts PowerShell"), (n1, "PowerShell goes outside"), (r1, "something new will start by itself"), (n2, "the new program talks to the outside")]
    sysmon.sort(key=lambda e: e["UtcTime"]); first = R.randint(20000, 90000)
    for i, e in enumerate(sysmon): e["EventRecordID"] = first + i
    for L in (security, system, power): L.sort(key=lambda e: e["TimeCreated"])
    return sysmon, security, system, power, [(e["EventRecordID"], what) for e, what in marks]

jl = lambda L: [json.dumps(e) for e in L]
save("normal.jsonl", jl(make(monday)[0])); sysmon, security, system, power, marks = make(today)
for f, L in (("sysmon", sysmon), ("security", security), ("system", system), ("powershell", power)): save(f + ".jsonl", jl(L))
save(".chain.json", [json.dumps(marks)])
save("config.xml", r"""<Sysmon schemaversion="4.82">
  <HashAlgorithms>SHA256</HashAlgorithms>
  <EventFiltering>

    <!-- 1. Programs that start: all, except these. Leo: Office opens the browser all day long, so I take it out -->
    <RuleGroup groupRelation="or">
      <ProcessCreate onmatch="exclude">
        <Image condition="end with">\backgroundTaskHost.exe</Image>
        <ParentImage condition="contains">\Office16\</ParentImage>
      </ProcessCreate>
    </RuleGroup>

    <!-- 3. Conversations: only these. Leo: with 443 there are too many -->
    <RuleGroup groupRelation="or">
      <NetworkConnect onmatch="include">
        <DestinationPort condition="is">80</DestinationPort>
        <DestinationPort condition="is">22</DestinationPort>
      </NetworkConnect>
    </RuleGroup>

    <!-- 7. Libraries: none. There are thousands -->
    <RuleGroup groupRelation="or">
      <ImageLoad onmatch="include" />
    </RuleGroup>

    <!-- 11. New files: only these -->
    <RuleGroup groupRelation="or">
      <FileCreate onmatch="include">
        <TargetFilename condition="end with">.exe</TargetFilename>
        <TargetFilename condition="end with">.js</TargetFilename>
        <TargetFilename condition="end with">.docm</TargetFilename>
      </FileCreate>
    </RuleGroup>

    <!-- 13. The registry: only these -->
    <RuleGroup groupRelation="or">
      <RegistryEvent onmatch="include">
        <TargetObject condition="contains">\CurrentVersion\RunOnce\</TargetObject>
      </RegistryEvent>
    </RuleGroup>

    <!-- 22. Names that somebody asks for: all, except the ones of Microsoft -->
    <RuleGroup groupRelation="or">
      <DnsQuery onmatch="exclude">
        <QueryName condition="end with">.microsoft.com</QueryName>
        <QueryName condition="end with">.windowsupdate.com</QueryName>
        <QueryName condition="end with">.office365.com</QueryName>
      </DnsQuery>
    </RuleGroup>

  </EventFiltering>
</Sysmon>""".split("\n"))
print(f"script={script}\ndocument={doc}\ndecoded={from_}\nautostart={name}\ntalk={ip2}\nother={pcs[second]}")
