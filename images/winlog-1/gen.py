import base64, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
names = ["mia", "leo", "sara", "tom", "nina", "omar", "vera", "hugo", "alba", "ivan", "rosa", "marc"]; R.shuffle(names)
pc = {n: f"PC-{i:02d}" for i, n in enumerate(R.sample(names, len(names)), 1)}
pool = R.sample(range(20, 240), 20)
inside = {n: f"10.20.0.{pool.pop()}" for n in names}
spray, single = f"203.0.113.{pool.pop()}", f"198.51.100.{pool.pop()}"
got, target, clicker, *_ = names
day = datetime(2026, 12, 22); T = lambda h, m=0, s=0: day + timedelta(hours=h, minutes=m, seconds=s)
rows = []
def ev(t, i, computer, user, typ="", address="", process="", parent="", detail=""): rows.append((t, i, computer, user, typ, address, process, parent, detail))
APPS = [("C:\\Program Files\\Office\\WINWORD.EXE", "C:\\Windows\\explorer.exe", "WINWORD.EXE minutes.docx"), ("C:\\Program Files\\Browser\\browser.exe", "C:\\Windows\\explorer.exe", "browser.exe"),
        ("C:\\Windows\\System32\\notepad.exe", "C:\\Windows\\explorer.exe", "notepad.exe list.txt"), ("C:\\Program Files\\Office\\EXCEL.EXE", "C:\\Windows\\explorer.exe", "EXCEL.EXE sales.xlsx")]
for n in names:
    for h in (8, 14):
        if R.random() < .4: ev(T(h, R.randint(0, 20)), 4625, pc[n], n, 2, "-", detail="Wrong password")
        ev(T(h, R.randint(21, 50), R.randint(0, 59)), 4624, pc[n], n, 2, "-", detail="Login")
    for _ in range(R.randint(6, 12)): ev(T(R.randint(9, 17), R.randint(0, 59), R.randint(0, 59)), 4624, "FILES", n, 3, inside[n], detail="Login")
    for _ in range(R.randint(12, 25)): p = R.choice(APPS); ev(T(R.randint(8, 17), R.randint(0, 59), R.randint(0, 59)), 4688, pc[n], n, process=p[0], parent=p[1], detail=p[2])
# people of IT who use PowerShell for their work
it = names[-1]
for _ in range(9): ev(T(R.randint(9, 17), R.randint(0, 59)), 4688, pc[it], it, process="C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe", parent="C:\\Windows\\explorer.exe", detail="powershell.exe Get-Service")
# many passwords for one user, without success
for i in range(R.randint(60, 90)): ev(T(20, 5) + timedelta(seconds=9 * i), 4625, "REMOTE", target, 10, single, detail="Wrong password")
# one password for every user, with success in one
for i, n in enumerate(R.sample([x for x in names if x != got], 11) + [got]):
    if n != got: ev(T(21, 40) + timedelta(seconds=70 * i), 4625, "REMOTE", n, 3, spray, detail="Wrong password")
    else: ev(T(21, 40) + timedelta(seconds=70 * i), 4624, "REMOTE", n, 3, spray, detail="Login")
remote = T(22, R.randint(5, 40), R.randint(0, 59)); ev(remote, 4624, "REMOTE", got, 10, spray, detail="Login")
# Word opens PowerShell with a hidden (and harmless) order
word = R.choice(["lighthouse", "paperboat", "snowglobe", "windmill", "teaspoon"]) + str(R.randint(10, 99))
code = base64.b64encode(f"Write-Output '{word}'  # harmless text for a lesson".encode("utf-16-le")).decode()
ev(T(11, R.randint(0, 59), 5), 4688, pc[clicker], clicker, process="C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe", parent="C:\\Program Files\\Office\\WINWORD.EXE", detail=f"powershell.exe -NoProfile -EncodedCommand {code}")
service = R.choice(["WinNetHelper", "PrintCacheSvc", "TimeSyncAgent", "AudioDriverHost"])
ev(T(10, 2), 7045, "FILES", it, detail="Service installed: BackupAgent - C:\\Program Files\\Backup\\agent.exe")
ev(remote + timedelta(minutes=6), 7045, "REMOTE", got, detail=f"Service installed: {service} - C:\\Users\\Public\\{service.lower()}.exe")
ev(remote + timedelta(minutes=9), 4720, "REMOTE", got, detail="User created: helpdesk2")
clear = remote + timedelta(minutes=14, seconds=R.randint(0, 40)); ev(clear, 1102, "REMOTE", got, detail="The audit log was cleared")
rows.sort(key=lambda r: r[0])
q = lambda x: '"' + str(x).replace('"', '""') + '"'
open("events.csv", "w").write('"Time","Id","Computer","User","LogonType","Address","Process","Parent","Detail"\n' + "".join(",".join([q(r[0].strftime("%Y-%m-%d %H:%M:%S"))] + [q(x) for x in r[1:]]) + "\n" for r in rows))
for k, v in dict(spray=spray, inside=got, remote=remote.strftime("%H:%M:%S"), office=pc[clicker], word=word, service=service, clear=clear.strftime("%H:%M:%S")).items(): print(f"{k}={v}")
