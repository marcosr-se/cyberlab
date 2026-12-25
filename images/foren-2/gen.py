import csv, hashlib, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom()
S = lambda n: timedelta(seconds=n)
f0 = lambda t: t.strftime("%Y-%m-%d %H:%M:%S") if t else ""
f7 = lambda t: f"{t:%Y-%m-%d %H:%M:%S}.{t.microsecond:06d}{(t.microsecond * 7) % 10}" if t else ""
hexa = lambda n: "".join(R.choice("0123456789ABCDEF") for _ in range(n))
def soft(t): return t.replace(microsecond=R.randint(1000, 999000))
def save(name, head, rows):
    head = head.split(",")
    with open(name, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, head, restval="", lineterminator="\n"); w.writeheader(); w.writerows(rows)

# The day: an evening of September, when the clock of the office is two hours ahead of UTC
day = datetime(2027, 9, R.choice([7, 8, 9, 14, 15, 16, 21, 22, 23])); taken = day + timedelta(days=1, hours=7, minutes=R.randint(5, 50))
user = R.choice("tom nina mia vera sara hugo lena paul".split()); sid = "S-1-5-21-" + "-".join(str(R.randint(10**8, 4 * 10**9)) for _ in range(3)) + "-1001"
plug = day + timedelta(hours=17, minutes=R.randint(2, 25), seconds=R.randint(0, 59))
t_run = plug + S(R.randint(70, 160)); t_drop = t_run + S(R.randint(20, 55)); t_key = t_drop + S(R.randint(2, 8))
t_open = t_key + S(R.randint(180, 300)); t_zip = t_open + S(R.randint(400, 600)); t_copy = t_zip + S(R.randint(150, 260))
t_site = t_copy + S(R.randint(150, 300)); t_del = t_site + S(R.randint(200, 420)); unplug = t_del + S(R.randint(60, 200))

A = R.choice(["CATALOG", "LAMPVIEW", "FAIRSHOW", "PRICEBOOK"]) + ".EXE"
folder, B = R.choice([("SoundTray", "soundtray.exe"), ("InkMonitor", "inkmonitor.exe"), ("DisplayFix", "displayfix.exe"), ("KeyLayout", "keylayout.exe")])
C = R.choice(["diskwiper.exe", "remotehand.exe", "passview.exe", "portprobe.exe"])
zipname = R.choice(["customers", "suppliers", "salaries", "orders"]); sheet = f"{zipname}-2027.xlsx"; zipname += ".zip"
away = R.choice(["holiday", "music", "recipes", "photos"]) + R.choice(["-old", "-2", "-copy"]) + ".zip"; came = R.choice(["price-list.pdf", "new-lamps.pdf", "welcome.pdf"])
size = R.randint(3_100_000, 9_800_000)
site, other = R.sample(["paperplane.example", "bigbox.example", "dropleaf.example", "sendit.example", "cloudshelf.example"], 2)
cdisk, vol, vol2 = hexa(8), hexa(8), hexa(8)
label, label2 = R.sample(["FAIR2027", "LAMPS", "NEWSAMPLES", "USBDISK", "CATALOGUE"], 2)

# Prefetch: the programs that ran
normal = [("CHROME.EXE", r"\PROGRAM FILES\GOOGLE\CHROME\APPLICATION"), ("EXCEL.EXE", r"\PROGRAM FILES\MICROSOFT OFFICE\ROOT\OFFICE16"), ("WINWORD.EXE", r"\PROGRAM FILES\MICROSOFT OFFICE\ROOT\OFFICE16"),
 ("OUTLOOK.EXE", r"\PROGRAM FILES\MICROSOFT OFFICE\ROOT\OFFICE16"), ("NOTEPAD.EXE", r"\WINDOWS\SYSTEM32"), ("EXPLORER.EXE", r"\WINDOWS"), ("SEARCHINDEXER.EXE", r"\WINDOWS\SYSTEM32"), ("TASKMGR.EXE", r"\WINDOWS\SYSTEM32"),
 ("MSPAINT.EXE", r"\WINDOWS\SYSTEM32"), ("CONSENT.EXE", r"\WINDOWS\SYSTEM32"), ("SVCHOST.EXE", r"\WINDOWS\SYSTEM32"), ("DLLHOST.EXE", r"\WINDOWS\SYSTEM32"), ("7ZFM.EXE", r"\PROGRAM FILES\7-ZIP"), ("LABELPRINT.EXE", r"\PROGRAM FILES\LABELPRINT"),
 ("ACRORD32.EXE", r"\PROGRAM FILES (X86)\ADOBE\ACROBAT READER DC\READER"), ("VLC.EXE", r"\PROGRAM FILES\VIDEOLAN\VLC"), ("LSASS.EXE", r"\WINDOWS\SYSTEM32"), ("SPOOLSV.EXE", r"\WINDOWS\SYSTEM32")]
normal = [n for n in normal if n[0] not in ("LSASS.EXE",)]
def work(d=None): return (d or day - timedelta(days=R.randint(1, 12))) + timedelta(hours=R.randint(6, 14), minutes=R.randint(0, 59), seconds=R.randint(0, 59))
cvol = f"\\VOLUME{{01d9{hexa(12).lower()}-{cdisk.lower()}}}"; uvol = f"\\VOLUME{{0000000000000000-{vol.lower()}}}"
P = []
def pf(name, folder_, last, count, volume, serial, first):
    before = [first] if count == 2 else sorted((last - S(R.randint(4000, 86400 * 9)) for _ in range(min(count - 1, 7))), reverse=True)
    h = hexa(8); row = dict(SourceFilename=f"D:\\collect\\C\\Windows\\prefetch\\{name}-{h}.pf", SourceCreated=f0(first + S(10)), SourceModified=f0(last + S(10)), SourceAccessed=f0(taken), ExecutableName=name, FullPath=f"{volume}{folder_}\\{name}",
     PathValidated=True, Hash=h, Size=R.randint(9000, 190000), Version="Windows 10 or Windows 11", RunCount=count, LastRun=f0(last), Volume0Name=volume, Volume0Serial=serial, Volume0Created="2025-02-11 08:14:52" if serial == cdisk else "",
     Directories=f"{cvol}\\WINDOWS, {cvol}\\WINDOWS\\SYSTEM32", FilesLoaded=f"{cvol}\\WINDOWS\\SYSTEM32\\NTDLL.DLL, {volume}{folder_}\\{name}", ParsingError=False)
    for i, t in enumerate(before): row[f"PreviousRun{i}"] = f0(t)
    P.append(row)
for n, d in normal:
    last = work(day) if R.random() < .6 else work(); pf(n, d, last, R.randint(5, 300), cvol, cdisk, day - timedelta(days=R.randint(20, 200)))
for r in P:
    if r["ExecutableName"] == "EXCEL.EXE": r["LastRun"] = f0(t_open - S(R.randint(3, 9)))
    if r["ExecutableName"] == "7ZFM.EXE": r["LastRun"] = f0(t_zip - S(R.randint(20, 60)))
    if r["ExecutableName"] == "CHROME.EXE": r["LastRun"] = f0(t_site - S(R.randint(8, 20)))
pf(A, "", t_run, 1, uvol, vol, t_run); pf(B.upper(), f"\\PROGRAMDATA\\{folder.upper()}", taken - S(R.randint(600, 2400)), 2, cvol, cdisk, t_key + S(1))
P.sort(key=lambda r: r["ExecutableName"])
PH = "Note,SourceFilename,SourceCreated,SourceModified,SourceAccessed,ExecutableName,FullPath,PathValidated,Hash,Size,Version,RunCount,LastRun," + ",".join(f"PreviousRun{i}" for i in range(7)) + ",Volume0Name,Volume0Serial,Volume0Created,Volume1Name,Volume1Serial,Volume1Created,Directories,FilesLoaded,ParsingError"
save("prefetch.csv", PH, P)

# Shortcuts: what was opened
docs = f"C:\\Users\\{user}\\Documents"; L = []
def lnk(target, opened, bytes_, drive="Fixed storage media (Hard drive)", serial=cdisk, lab="", net=False, first=None):
    name = target.split("\\")[-1]; made = opened - S(R.randint(90000, 900000)) if not first else first - S(R.randint(20, 60)) if first == opened else opened - S(R.randint(900000, 5000000))
    L.append(dict(SourceFile=f"D:\\collect\\C\\Users\\{user}\\AppData\\Roaming\\Microsoft\\Windows\\Recent\\{name}.lnk", SourceCreated=f0(first or opened - S(R.randint(0, 1) * R.randint(5000, 400000))), SourceModified=f0(opened), SourceAccessed=f0(taken),
     TargetCreated=f0(made), TargetModified=f0(made), TargetAccessed=f0(opened), FileSize=bytes_, WorkingDirectory="\\".join(target.split("\\")[:-1]) + ("\\" if target[1:3] == ":\\" and target.count("\\") == 1 else ""), FileAttributes="FileAttributeArchive",
     HeaderFlags="HasTargetIdList, HasLinkInfo, HasRelativePath, HasWorkingDir, IsUnicode, DisableKnownFolderTracking", DriveType="(None)" if net else drive, VolumeSerialNumber="" if net else serial, VolumeLabel=lab, LocalPath="" if net else target, NetworkPath=target if net else "", MachineID="files" if net else f"pc-{user}"))
usb = "Removable storage media (Floppy, USB)"
for n in R.sample(["letter-to-bank.docx", "holidays.xlsx", "shop-window.jpg", "minutes-monday.docx", "warranty.pdf", "opening-hours.docx", "invoice-0831.pdf", "new-logo.png"], 6): lnk(f"{docs}\\{n}", work(), R.randint(14000, 900000))
old = day - timedelta(days=R.randint(3, 9)); lnk("E:\\fair-stand.jpg", work(old), R.randint(1_000_000, 3_000_000), usb, vol2, label2)
lnk(f"\\\\FILES\\office\\{sheet}", t_open, R.randint(700000, 2900000), net=True); lnk(f"E:\\{came}", plug + S(R.randint(20, 50)), R.randint(200000, 900000), usb, vol, label, first=plug + S(20)); lnk(f"E:\\{away}", t_copy, size, usb, vol, label, first=t_copy)
R.shuffle(L); LH = "SourceFile,SourceCreated,SourceModified,SourceAccessed,TargetCreated,TargetModified,TargetAccessed,FileSize,RelativePath,WorkingDirectory,FileAttributes,HeaderFlags,DriveType,VolumeSerialNumber,VolumeLabel,LocalPath,NetworkPath,CommonPath,Arguments,TargetIDAbsolutePath,TargetMFTEntryNumber,TargetMFTSequenceNumber,MachineID,MachineMACAddress,MACVendor,TrackerCreatedOn,ExtraBlocksPresent,Name,IconLocation,ShowWindow,EnvironmentVariables,VolumeDroid,FileDroid,VolumeDroidBirth,FileDroidBirth,Anomalies"
save("lnk.csv", LH, L)

# Registry: the clock, the sticks, what starts by itself, what was opened with the mouse
G = []; cfg = "D:\\collect\\C\\Windows\\System32\\config\\"; ntu = f"D:\\collect\\C\\Users\\{user}\\NTUSER.DAT"
def reg(hive, typ, desc, cat, key, name, vt, data, when, d2="", d3=""): G.append(dict(HivePath=hive, HiveType=typ, Description=desc, Category=cat, KeyPath="ROOT\\" + key, ValueName=name, ValueType=vt, ValueData=data, ValueData2=d2, ValueData3=d3, Recursive=False, Deleted=False, LastWriteTimestamp=f7(soft(when))))
reg(cfg + "SYSTEM", "SYSTEM", "System Time Zone Information", "System Info", "ControlSet001\\Control\\TimeZoneInformation", "TimeZoneKeyName", "RegSz", "Romance Standard Time", datetime(2027, 3, 28, 1, 0, 0))
makers = R.sample([("Kingston", "DataTraveler_3.0", "Kingston DataTraveler 3.0 USB Device"), ("SanDisk", "Ultra", "SanDisk Ultra USB Device"), ("Verbatim", "STORE_N_GO", "Verbatim STORE N GO USB Device"), ("Generic", "Flash_Disk", "Generic Flash Disk USB Device")], 3)
morning = day + timedelta(hours=7, minutes=R.randint(0, 50)); sticks = [(plug, unplug, plug), (morning, morning + S(R.randint(600, 3000)), day - timedelta(days=R.randint(30, 200))), (work(old).replace(hour=8), work(old).replace(hour=14), old - timedelta(days=R.randint(20, 90)))]
serials = [hexa(20) + "&0" for _ in sticks]
for (mk, ti, dev), (on, off, first), ser in sorted(zip(makers, sticks, serials), key=lambda z: z[2]):
    reg(cfg + "SYSTEM", "SYSTEM", "USBSTOR", "Devices", f"ControlSet001\\Enum\\USBSTOR\\Disk&Ven_{mk}&Prod_{ti}&Rev_1.00", "Multiple", "(plugin)", f"Manufacturer: Ven_{mk} Title: Prod_{ti} Version: Rev_1.00 SerialNumber: {ser} DeviceName: {dev} DiskId: {{{hexa(8).lower()}-{hexa(4).lower()}-11ee-{hexa(4).lower()}-{hexa(12).lower()}}}", first,
        f"Timestamp: {f7(soft(on))}", f"Installed: {f7(soft(first))}FirstInstalled: {f7(soft(first))}LastConnected: {f7(soft(on))}LastRemoved: {f7(soft(off))}")
run = "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run"
for n, d, t in [("SecurityHealth", "%windir%\\system32\\SecurityHealthSystray.exe", work()), ("LabelPrint", '"C:\\Program Files\\LabelPrint\\labelprint.exe" /tray', work())]: reg(cfg + "SOFTWARE", "SOFTWARE", "Run (SYSTEM)", "Autoruns", "Microsoft\\Windows\\CurrentVersion\\Run", n, "RegSz", d, day - timedelta(days=60))
for n, d in [("OneDrive", f'"C:\\Users\\{user}\\AppData\\Local\\Microsoft\\OneDrive\\OneDrive.exe" /background'), (folder, f"C:\\ProgramData\\{folder}\\{B}")]: reg(ntu, "NTUSER", "Run (NTUSER)", "Autoruns", run, n, "RegSz", d, t_key)
rot = lambda s: "".join(chr((ord(c) - b + 13) % 26 + b) if (b := 65 if c.isupper() else 97) <= ord(c) < b + 26 else c for c in s)
ua = "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Explorer\\UserAssist\\{CEBFF5CD-ACE2-4F4F-9178-9926F41749EA}\\Count"
for p in P:
    n = p["ExecutableName"]
    if n in ("CHROME.EXE", "EXCEL.EXE", "WINWORD.EXE", "7ZFM.EXE", "NOTEPAD.EXE", "LABELPRINT.EXE") or n == A:
        path = f"E:\\{A}" if n == A else {"CHROME.EXE": r"C:\Program Files\Google\Chrome\Application\chrome.exe", "NOTEPAD.EXE": r"C:\Windows\System32\notepad.exe", "7ZFM.EXE": r"C:\Program Files\7-Zip\7zFM.exe", "LABELPRINT.EXE": r"C:\Program Files\LabelPrint\labelprint.exe"}.get(n, "C:\\Program Files\\Microsoft Office\\root\\Office16\\" + n)
        reg(ntu, "NTUSER", "UserAssist", "Program Execution", ua, rot(path), "(plugin)", path, t_site, f"Last executed: {f7(soft(datetime.strptime(p['LastRun'], '%Y-%m-%d %H:%M:%S')))}", f"Run count: {1 if n == A else R.randint(4, 90)}")
recent = sorted(L, key=lambda r: r["SourceModified"], reverse=True)
for i, r in enumerate(recent[:6]):
    n = r["SourceFile"].split("\\")[-1][:-4]; e = "." + n.split(".")[-1]
    reg(ntu, "NTUSER", "RecentDocs", "User Activity", "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Explorer\\RecentDocs", str(40 - i), "(plugin)", f"Lnk: {n.rsplit('.', 1)[0]}.lnk Target: {n}", t_copy, f"Opened on: {f7(soft(t_copy)) if i == 0 else ''} Ext last open: ", f"MRU: {i}")
save("registry.csv", "HivePath,HiveType,Description,Category,KeyPath,ValueName,ValueType,ValueData,ValueData2,ValueData3,Comment,Recursive,Deleted,LastWriteTimestamp,PluginDetailFile", G)

# Amcache: the programs that are there, or were. One of them has never run, as far as we can see
M = []
def am(path, name, pub, when, sz): M.append(dict(ApplicationName="Unassociated", ProgramId="0006" + hexa(40).lower(), FileKeyLastWriteTimestamp=f0(when), SHA1=hashlib.sha1((path + hexa(8)).encode()).hexdigest(), IsOsComponent="windows" in path, FullPath=path.lower(), Name=name.lower(), FileExtension=".exe", ProductName="", Size=sz, BinaryType="pe64_amd64", IsPeFile=True, Usn=R.randint(10**8, 10**9), Language=1033, Publisher=pub))
for n, d in normal: am("c:" + d + "\\" + n, n, "microsoft corporation" if "MICROSOFT" in d or "WINDOWS" in d else "", day - timedelta(days=R.randint(20, 100), hours=5), R.randint(90000, 5_000_000))
am("e:\\" + A, A, "", t_run + S(90), R.randint(300000, 2000000)); bsize = R.randint(80000, 400000); am(f"c:\\programdata\\{folder}\\{B}", B, "", t_run + S(90), bsize)
am(f"c:\\users\\{user}\\downloads\\{C}", C, "", day - timedelta(days=R.randint(2, 8), hours=6), R.randint(100000, 900000)); R.shuffle(M)
save("amcache.csv", "ApplicationName,ProgramId,FileKeyLastWriteTimestamp,SHA1,IsOsComponent,FullPath,Name,FileExtension,LinkDate,ProductName,Size,Version,ProductVersion,LongPathHash,BinaryType,IsPeFile,BinFileVersion,BinProductVersion,Usn,Language,Description,OriginalFileName,Publisher,Sha256,KeyName,AppxPackageFullName,AppxPackageRelativeId", M)

# The Recycle Bin, and the MFT with the two dates of each file
F = []; entry = [R.randint(80, 200)]; six = lambda: "".join(R.choice("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") for _ in range(6)); code = six()
def mft(folder_, name, si, fn=None, mod=None, bytes_=None, use=True, is_dir=False):
    entry[0] += R.randint(1, 60); mod = mod or si; differs = fn and fn != si
    F.append(dict(EntryNumber=entry[0], SequenceNumber=R.randint(1, 9), ParentEntryNumber=R.randint(5, 9000), ParentSequenceNumber=1, InUse=use, ParentPath="." + folder_, FileName=name, Extension="" if is_dir else os.path.splitext(name)[1], IsDirectory=is_dir, HasAds=False, IsAds=False,
     FileSize=0 if is_dir else bytes_ or R.randint(2000, 3_000_000), Created0x10=f7(si), Created0x30=f7(fn) if differs else "", LastModified0x10=f7(mod), LastModified0x30=f7(fn) if differs else "", LastRecordChange0x10=f7(fn or mod), LastAccess0x10=f7(max(mod, si)), UpdateSequenceNumber=R.randint(10**8, 10**9),
     LogfileSequenceNumber=R.randint(10**9, 10**10), SecurityId=R.randint(200, 3000), SiFlags="Archive", ReferenceCount=1, NameType="Win32", Timestomped=bool(differs and si < fn), uSecZeros=si.microsecond == 0 or mod.microsecond == 0, Copied=mod < si, FnAttributeId=2, OtherAttributeId=3, SourceFile="D:\\collect\\C\\$MFT"))
for n, d in normal:
    d = d.title().replace("X86", "x86").replace("Labelprint", "LabelPrint").replace("Videolan", "VideoLAN"); inst = soft(day - timedelta(days=R.randint(100, 400), seconds=R.randint(0, 40000)))
    if "Windows" in d: mft(d, n.lower(), inst, mod=inst - S(R.randint(10**6, 10**7)))
    else: mft(d, n.lower(), soft(inst - S(R.randint(10**6, 10**7))).replace(microsecond=0) if R.random() < .7 or n[0] == "V" else inst, inst)
for i in range(R.randint(120, 170)): t = soft(day - timedelta(days=R.randint(10, 400), seconds=R.randint(0, 80000))); mft(R.choice([r"\Windows\System32", r"\Windows\System32\drivers", r"\Windows\WinSxS\Temp", r"\Program Files\Common Files"]), "".join(R.choice("abcdefgimnoprstw") for _ in range(R.randint(5, 9))) + R.choice([".dll", ".sys", ".dll", ".mui"]), t, mod=t - S(R.randint(10**5, 10**7)))
for r in L:
    if r["LocalPath"].startswith("C:"): t = soft(datetime.strptime(r["TargetCreated"], "%Y-%m-%d %H:%M:%S")); mft(docs[2:], r["LocalPath"].split("\\")[-1], t, bytes_=r["FileSize"])
for n in ["desktop.ini", "notes.txt", "list-for-tom.txt", "stock.csv", "window-2.jpg"]: mft(docs[2:], n, soft(work()))
mft(f"\\Users\\{user}\\Downloads", "7z2301-x64.exe", soft(work())); mft(f"\\Users\\{user}\\Downloads", C, soft(work(day - timedelta(days=10))))
mft("\\ProgramData", "LabelPrint", soft(day - timedelta(days=60)), is_dir=True); mft("\\ProgramData\\LabelPrint", "printers.xml", soft(day - timedelta(days=60))); mft("\\ProgramData", folder, soft(t_drop - S(1)), is_dir=True)
false = datetime(R.choice([2021, 2022, 2023]), R.randint(1, 12), R.randint(1, 28), R.randint(6, 16), R.randint(0, 59), R.randint(0, 59)); mft(f"\\ProgramData\\{folder}", B, false, soft(t_drop), mod=false, bytes_=bsize)
mft(f"\\Users\\{user}\\AppData\\Local\\Temp", "~DF" + hexa(8) + ".tmp", soft(t_open + S(20)), use=False)
bin_ = f"\\$Recycle.Bin\\{sid}"; D = [(code, f"{docs}\\{zipname}", size, t_del, t_zip)]
for n in R.sample(["draft.docx", "old-prices.xlsx", "scan0012.pdf", "todo.txt", "poster.png"], 4): t = work(); D.append((six(), f"{docs}\\{n}", R.randint(9000, 800000), t, t - S(R.randint(4000, 400000))))
R.shuffle(D)
for c, path, b, gone, made in D: e = os.path.splitext(path)[1]; mft(bin_, f"$R{c}{e}", soft(made), bytes_=b); mft(bin_, f"$I{c}{e}", soft(gone), bytes_=R.randint(90, 160))
R.shuffle(F); F.sort(key=lambda r: r["EntryNumber"])
save("mft.csv", "EntryNumber,SequenceNumber,ParentEntryNumber,ParentSequenceNumber,InUse,ParentPath,FileName,Extension,IsDirectory,HasAds,IsAds,FileSize,Created0x10,Created0x30,LastModified0x10,LastModified0x30,LastRecordChange0x10,LastRecordChange0x30,LastAccess0x10,LastAccess0x30,UpdateSequenceNumber,LogfileSequenceNumber,SecurityId,ZoneIdContents,SiFlags,ObjectIdFileDroid,ReparseTarget,ReferenceCount,NameType,LoggedUtilStream,Timestomped,uSecZeros,Copied,FnAttributeId,OtherAttributeId,SourceFile,ResidentDataBase64,ResidentDataHex,ResidentDataASCII,ParseErrors,ResidentDataDecoded", F)
save("bin.csv", "SourceName,FileType,FileName,FileSize,DeletedOn,Removed", [dict(SourceName=f"D:\\collect\\C{bin_}\\$I{c}{os.path.splitext(p)[1]}", FileType="$I", FileName=p, FileSize=b, DeletedOn=f0(g), Removed=False) for c, p, b, g, m in D])

# The browser, in the time of the office. With that clock, another page seems to be in the middle
two = timedelta(hours=2); V = []
pages = [("https://news.example/", "News of today"), ("https://weather.example/week", "The weather this week"), ("https://lantern.example/panel", "Lantern: panel"), ("https://maps.example/route", "Maps"), ("https://recipes.example/soup", "Pumpkin soup"), ("https://trains.example/times", "Train times")]
def visit(t, url, title): V.append((t + two, url, title))
for d in range(0, 6):
    for _ in range(R.randint(4, 7)):
        t = work(day - timedelta(days=d)).replace(hour=R.randint(6, 13)); visit(t, *R.choice(pages))
mid = t_zip + (t_del - t_zip) / 2; visit(mid.replace(microsecond=0) - two, f"https://{other}/help", f"{other}: help"); visit(t_site, f"https://{site}/upload", f"{site}: send a file")
visit(t_run - S(R.randint(900, 1500)), *pages[0]); visit(unplug + S(R.randint(100, 500)), *pages[5])
V.sort(); R2 = R.randint(4000, 9000)
save("history.csv", "URL,Title,Visit Time,Visit Count,Visited From,Visit Type,Visit Duration,Web Browser,User Profile,Browser Profile,URL Length,Typed Count,History File,Record ID", [{"URL": u, "Title": ti, "Visit Time": f"{t:%d/%m/%Y %H:%M:%S}", "Visit Count": R.randint(1, 9), "Visit Type": "Link", "Web Browser": "Chrome", "User Profile": user, "Browser Profile": "Default", "URL Length": len(u), "Typed Count": 0, "History File": f"D:\\collect\\C\\Users\\{user}\\AppData\\Local\\Google\\Chrome\\User Data\\Default\\History", "Record ID": R2 + i} for i, (t, u, ti) in enumerate(V)])

open("show.py", "w").write('''# python3 show.py FILE COLUMN COLUMN ...     only those columns of a CSV file
import csv, sys

columns = sys.argv[2:]
for row in csv.DictReader(open(sys.argv[1])):
    print(",".join([row[c] for c in columns]))
''')
open("timeline.py", "w").write(r'''# Everything that happened, in one list. Leo wrote it at half past six on a Friday.
import csv
from datetime import datetime, timedelta

events = []

def date(text):                      # "2027-09-21 17:05:11.1234567": the first 19 characters are enough
    return datetime.strptime(text[:19], "%Y-%m-%d %H:%M:%S")

for r in csv.DictReader(open("prefetch.csv")):
    events.append((date(r["LastRun"]), "ran", r["ExecutableName"]))

for r in csv.DictReader(open("lnk.csv")):
    events.append((date(r["SourceModified"]), "opened", r["LocalPath"] + r["NetworkPath"]))

for r in csv.DictReader(open("registry.csv")):
    if r["Description"] == "USBSTOR":
        text = r["ValueData3"]
        events.append((date(text.split("LastConnected: ")[1]), "stick in", r["KeyPath"].split("Disk&")[1]))
        events.append((date(text.split("LastRemoved: ")[1]), "stick out", r["KeyPath"].split("Disk&")[1]))

for r in csv.DictReader(open("mft.csv")):
    if "Windows" not in r["ParentPath"] and "Program Files" not in r["ParentPath"]:
        when = r["Created0x10"]
        events.append((date(when), "created", r["ParentPath"] + "\\" + r["FileName"]))

for r in csv.DictReader(open("bin.csv")):
    events.append((date(r["DeletedOn"]), "thrown away", r["FileName"]))

for r in csv.DictReader(open("history.csv")):
    when = datetime.strptime(r["Visit Time"], "%d/%m/%Y %H:%M:%S")
    events.append((when, "visited", r["URL"]))

for when, kind, what in events:
    print(when, kind, what, sep="  ")
''')
names = sorted(n for n in os.listdir(".") if n.endswith(".csv"))
open("hashes.txt", "w").write("".join(f"{hashlib.sha256(open(n, 'rb').read()).hexdigest()}  {n}\n" for n in names))
open("collection.txt", "w").write(f"""Computer: PC-{user.upper()}, in the office. Windows 11. Its user: {user}.
Collected by Ada, {taken:%Y-%m-%d} at {taken + two:%H:%M}, office time ({taken:%H:%M} UTC), with KAPE, to a new disk.
The computer was on. It stays in the cupboard of Ada, with the key in her pocket.
Tables made afterwards from the copy, with the tools of Eric Zimmerman. Their dates are in UTC.
history.csv was made with another tool, which used the clock of the office.
The hash of each table is in hashes.txt.
""")
print(f"gone={A}\npresent={C}\nstick={serials[0]}\ncreated={t_drop:%H:%M:%S}\nout={away}\nvisited={site}")
