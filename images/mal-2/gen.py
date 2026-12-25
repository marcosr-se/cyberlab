# Invents a suspicious document and everything that an analyst has about it. All of it is text for reading:
# the documents have no macro inside, the macros are cut where they would start something, and no program exists.
import base64, hashlib, os, random, sys, zipfile
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
for d in ("quarantine", "family", "clean", "sandbox", "programs"): os.makedirs(d)
R = random.SystemRandom(); CUT = "[cut by the lab]"
day = R.choice(["2027-11-09", "2027-11-10", "2027-11-16", "2027-11-17"])
def write(name, text): open(name, "w").write(text.strip("\n") + "\n")

# The words of this start
base = R.choice(["invoice", "transport", "contract", "refund"]); number = R.randint(1000, 9999); doc = f"{base}-{number}.docm"
hosts = R.sample([f"{a}-{b}{R.randint(10, 99)}.example" for a in ("quiet", "paper", "blue", "north", "early") for b in ("parcel", "ledger", "garden", "harvest", "corner")], 4)
first, second = hosts[:2]
program = R.choice(["powershell.exe", "wscript.exe", "mshta.exe"])
start = R.choice(["Document_Close", "AutoClose"])
saved = R.choice(["ledgerhelp", "printerfix", "fontcache2", "scanhelper"]) + ".exe"
six = R.sample([f"att-{n}" for n in range(1000, 9999)], 7)

# The quarantine: seven documents without their ending. A document of Office is a zip
KIND = {"docx": "word/document.xml", "docm": "word/document.xml", "xlsx": "xl/workbook.xml", "xlsm": "xl/workbook.xml", "pptx": "ppt/presentation.xml"}
def document(name, kind, text):
    main = KIND[kind]; folder = main.split("/")[0]
    with zipfile.ZipFile(f"quarantine/{name}", "w", zipfile.ZIP_DEFLATED) as z:
        def put(n, data): z.writestr(zipfile.ZipInfo(n), data, zipfile.ZIP_DEFLATED)   # 1980, like the real ones
        put("[Content_Types].xml", '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"></Types>')
        put("_rels/.rels", '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"></Relationships>')
        put(main, f'<?xml version="1.0"?>\n<text>{text}</text>\n')
        if kind.endswith("m"): put(f"{folder}/vbaProject.bin", "The lab has taken the macro out, and has put this sentence in its place.\n")
        put(f"{folder}/media/image1.png", b"\x89PNG\r\n\x1a\n" + os.urandom(R.randint(6000, 30000)))
        put("docProps/core.xml", f'<?xml version="1.0"?><core><created>{day}</created></core>')
lure = "This document was made with another version of Word. Press ENABLE CONTENT to see it."
kinds = [("docm", lure), ("xlsm", "Accounts of the month. The button prints the labels."), ("docx", "Opening hours for December."), ("docx", "Minutes of the meeting: the new lamps, and who brings the cake."), ("xlsx", "Stock of the shop."), ("pptx", "Lamps for the autumn."), ("docx", "How to write a macro in Word: a course for beginners.")]
for name, (kind, text) in zip(six, kinds): document(name, kind, text)
bad, accounts = six[:2]
sha = {n: hashlib.sha256(open(f"quarantine/{n}", "rb").read()).hexdigest() for n in six}

# The macros, as "olevba -c" prints them. The lines that would start a program are cut
def printed(name, kind, module, code):
    folder = "xl" if kind == "xlsm" else "word"; line = "-" * 79
    return f"""olevba 0.60.2 on Python 3.11.2 - http://decalage.info/python/oletools
{'=' * 79}
FILE: {name}
Type: OpenXML
{line}
VBA MACRO {module}.cls 
in file: {folder}/vbaProject.bin - OLE stream: 'VBA/{module}'
{'- ' * 40}
{code.strip()}
"""
def word(): return "".join(R.choice("bcdfglmnprst") + R.choice("aeiou") for _ in range(3))
def pieces(text):
    cuts = sorted(R.sample(range(1, len(text)), 3)); return " & ".join(f'"{text[a:b]}"' for a, b in zip([0, *cuts], [*cuts, len(text)]))
def macro(when, tool, host, name, case, call):
    a, b, c, d = R.sample([word() for _ in range(30)], 4); k = R.randint(3, 9)
    run = f'CreateObject("WScript.Shell").{CUT}' if call else f"Shell {CUT}"
    code = f"""
Private Sub {when}()
    ' {b}: {R.choice(['ready', 'page', 'paper', 'colour'])} {R.randint(100, 999)}
    {a} = StrReverse({pieces(tool[::-1])})
    For Each {b} In Array({', '.join(str(ord(x) + k) for x in f'https://{host}/' + word())})
        {c} = {c} & Chr({b} - {k})
    Next
    {d} = "{base64.b64encode(name.encode()).decode()}"
    {run}
End Sub"""
    for w in ("StrReverse", "Shell", when) if case else (): code = code.replace(w, case(w))
    return code
write("family/ours.txt", printed(doc, "docm", "ThisDocument", macro(start, program, first, saved, None, False)))
other = [str.lower, str.upper]; R.shuffle(other); when = ["Document_Open", R.choice(["AutoOpen", "AutoClose"])]; R.shuffle(when)
for i in (0, 1):
    write(f"family/brother-{i + 1}.txt", printed(f"{R.choice(['order', 'delivery', 'tax'])}-{R.randint(1000, 9999)}.docm", "docm", "ThisDocument", macro(when[i], R.choice(["powershell.exe", "wscript.exe", "mshta.exe"]), hosts[2 + i], word() + ".exe", other[i], i == 0)))
write("clean/accounts.txt", printed("accounts.xlsm", "xlsm", "ThisWorkbook", f"""
Private Sub Workbook_Open()
    ' Tom, accounts: opens the program of the labels
    tool = "C:\\Program Files\\LabelPrint\\labelprint.exe"
    MsgBox "Good morning." & Chr(10) & "The labels are ready."
    Shell {CUT}
End Sub"""))
write("clean/letters.txt", printed("letter-template.docm", "docm", "ThisDocument", f"""
Sub AutoOpen()
    ' Mia: the program of the envelopes, next to the letter
    path = Chr(34) & "C:\\Program Files\\Envelopes\\envelopes.exe" & Chr(34)
    Shell {CUT}
End Sub"""))
write("clean/orders.txt", printed("order-form.docm", "docm", "ThisDocument", """
Private Sub Document_Open()
    ' The last letter of an order number is a check. Turn it round to read it first
    code = StrReverse(ActiveDocument.Name)
    MsgBox "Order form" & Chr(10) & "Check: " & Left(code, 1)
End Sub"""))
write("clean/folders.txt", printed("folder-tool.docm", "docm", "Tools", f"""
Sub OpenMyFolder()
    ' Nina: only when somebody presses the button. Finds the last bar of a path
    place = InStr(StrReverse(ActiveDocument.FullName), "\\")
    Set tool = CreateObject("WScript.Shell")
    tool.{CUT}
End Sub"""))
write("lure.yar", f"""
// Leo: this finds the {base} of {day}
rule Lure
{{
    strings:
        $a = "{start}"
        $b = "Shell"
    condition:
        any of them
}}""")

# Which computers have a copy, and with which mark
people = ["vera", "nina", "tom", "mia", "leo", "ada"]; R.shuffle(people); C = []; at = lambda: f"{day}T{R.randint(8, 10):02}:{R.randint(0, 59):02}Z"
def copy(p, path, h, zone, opened=""): C.append(f"PC-{p.upper()},{p},{path},{zone},{opened},{h}")
who, looked, *rest = people
copy(who, f"E:\\{doc}", sha[bad], "", at()); copy(looked, f"C:\\Users\\{looked}\\Downloads\\{doc}", sha[bad], "3", at())
for p in rest[:2]: copy(p, f"C:\\Users\\{p}\\Downloads\\{doc}", sha[bad], "3")
for p in people: copy(p, f"C:\\Office\\accounts-{p}.xlsm" if p in ("tom", who) else f"C:\\Users\\{p}\\Documents\\accounts.xlsm", sha[accounts], "", at())
for n in six[2:]:
    for p in R.sample(people, 3): copy(p, f"C:\\Users\\{p}\\Downloads\\{n}", sha[n], "3", R.choice(["", at()]))
R.shuffle(C); write("copies.csv", "computer,person,path,zone_id,opened,sha256\n" + "\n".join(C))

# Two reports of a sandbox about the same document
ip1, ip2 = f"198.51.100.{R.randint(2, 250)}", f"203.0.113.{R.randint(2, 250)}"; t = R.randint(58, 66); key = saved[:-4].capitalize()
head = lambda n, long, does: f"""REPORT {n}        {doc}
SHA-256         {sha[bad]}
Machine         Windows 11, Office, user "john", 1 processor, 2 GB of memory
Watched for     {long} seconds
What it did     {does}
"""
win = ["  +12 s   svchost.exe        ctldl.windowsupdate.com          192.0.2.14", "  +15 s   WINWORD.EXE        officeclient.microsoft.com       192.0.2.61"]
write("sandbox/first.txt", head(1, 120, "opened the document, pressed Enable content, and waited") + f"""
[processes]
  +0 s    WINWORD.EXE

[files]
  +1 s    WINWORD.EXE        C:\\Users\\john\\Desktop\\~${doc[2:]}

[registry]
  nothing new

[network: names that were asked for]
""" + "\n".join(win) + """

Points          1 of 10. Nothing bad was seen
""")
net = win + [f"  +{t + 2} s   {program:<18} {first:<32} {ip1}"] + [f"  +{t + s} s{' ' * (t + s < 100)}  {saved:<18} {second:<32} {ip2}" for s in (9, 69, 129)]
net.insert(4, f"  +{t + 20} s   svchost.exe        settings-win.data.microsoft.com  192.0.2.88")
write("sandbox/second.txt", head(2, 600, "opened the document, pressed Enable content, closed it after a minute, and waited") + f"""
[processes]
  +0 s    WINWORD.EXE
  +{t} s   └─ {program}         command line: {CUT}
  +{t + 6} s      └─ {saved}

[files]
  +1 s    WINWORD.EXE        C:\\Users\\john\\Desktop\\~${doc[2:]}
  +{t + 5} s   {program:<18} C:\\Users\\john\\AppData\\Roaming\\{saved}

[registry]
  +{t + 7} s   {saved:<18} HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run\\{key}

[network: names that were asked for]
""" + "\n".join(net) + """

Points          9 of 10. A document starts a program, which brings another one, which stays
""")

# Four programs of Windows seen from outside. One is packed
def sect(rows): return "\n".join(f"{n:<10} {v:>12} {r:>14} {e:>9.2f}{'   ' + x if x else ''}" for n, v, r, e, x in rows)
def sheet(name, rows, count, imports): return f"{name}\n\nName        VirtualSize  SizeOfRawData   Entropy\n{sect(rows)}\n\nImported functions: {count}\n  " + "\n  ".join(imports)
r = lambda a, b: R.randint(a, b) * 512; e = lambda a, b: R.uniform(a, b)
def pair(a, b): n = r(a, b); return n - R.randint(1, 500), n
usual = ["KERNEL32.dll   CreateFileW, ReadFile, WriteFile, CloseHandle, GetLastError, …", "USER32.dll     CreateWindowExW, ShowWindow, MessageBoxW, LoadIconW, …", "GDI32.dll      SelectObject, DeleteObject, TextOutW, …"]
normal = lambda: [(".text", *pair(200, 700), e(6.1, 6.6), ""), (".rdata", *pair(60, 200), e(4.6, 5.4), ""), (".data", *pair(10, 40), e(1.5, 3.2), "")]
odd = R.choice([".qz", ".vn", ".wk"]); big = r(300, 700)
S = [("packed", [(odd + "0", big, 0, 0.0, ""), (odd + "1", *pair(150, 280), e(7.88, 7.97), ""), (".rsrc", *pair(4, 12), e(3.8, 4.9), "")], 4, ["KERNEL32.dll   LoadLibraryA, GetProcAddress, VirtualProtect, ExitProcess"]),
     ("photos", normal() + [(".rsrc", *pair(900, 3000), e(7.7, 7.9), "photos and icons")], R.randint(150, 320), usual),
     ("strange", normal() + [(".gfids", *pair(1, 3), e(1.2, 2.4), ""), (".00cfg", *pair(1, 1), e(0.1, 0.4), ""), (".rsrc", *pair(10, 60), e(4.1, 5.2), "")], R.randint(120, 260), usual),
     ("net", [(".text", *pair(40, 160), e(5.3, 5.9), "made with .NET"), (".rsrc", *pair(3, 9), e(3.5, 4.6), ""), (".reloc", *pair(1, 1), 0.10, "")], 1, ["mscoree.dll    _CorExeMain"])]
R.shuffle(S)
for i, (what, rows, count, imports) in enumerate(S, 1):
    write(f"programs/p{i}.txt", sheet(f"p{i}", rows, count, imports))
    if what == "packed": packed = f"p{i}"
CAN = {"A": ["USER32.dll     SetWindowsHookExW", "USER32.dll     GetAsyncKeyState"], "B": ["GDI32.dll      BitBlt", "GDI32.dll      CreateCompatibleBitmap"], "C": ["USER32.dll     OpenClipboard", "USER32.dll     GetClipboardData"], "D": ["ADVAPI32.dll   OpenSCManagerW", "ADVAPI32.dll   CreateServiceW"], "E": ["KERNEL32.dll   CreateToolhelp32Snapshot", "KERNEL32.dll   Process32NextW"]}
can = sorted(R.sample(sorted(CAN), 3))
L = [f"KERNEL32.dll   {x}" for x in ("CreateFileW", "ReadFile", "WriteFile", "CloseHandle", "GetLastError", "Sleep", "HeapAlloc", "GetTickCount64")] + [f"ADVAPI32.dll   {x}" for x in ("RegOpenKeyExW", "RegSetValueExW", "RegCloseKey")] + [f"WINHTTP.dll    {x}" for x in ("WinHttpOpen", "WinHttpConnect", "WinHttpSendRequest")] + ["USER32.dll     GetSystemMetrics", "USER32.dll     LoadIconW"]
for c in can: L += CAN[c]
write("programs/unpacked.txt", f"{saved}, as the sandbox found it in the memory, when it was already open\nImported functions: {len(L)}\n\n" + "\n".join(sorted(L)))

write("entropy.py", """
import math, sys
for name in sys.argv[1:]:
    data = open(name, "rb").read()
    counts = [data.count(b) for b in set(data)]
    print(round(sum(n / len(data) * math.log2(len(data) / n) for n in counts), 2), name)""")
write("README.txt", f"""
{day}. The mail server keeps every attachment for a month, with a number and without its name.
A supplier telephones: an email that is not theirs is going round, with their logo and a document, {doc}.

quarantine/   the seven attachments of the morning
family/       ours.txt is the macro of {doc}. The two brothers come from other companies (TLP:GREEN)
clean/        macros of Lantern, written by colleagues
copies.csv    which computers have a copy of those files
sandbox/      two reports about {doc}
programs/     four programs that nobody knows, seen from outside, and one that was opened
lure.yar      the rule of Leo""")
print(f"box={bad}\nstart={start}\nprogram={program}\nserver={first}\nmark=PC-{who.upper()}\ntalk={second.replace('.', '[.]')}\npacked={packed}\ncan={''.join(can)}")
