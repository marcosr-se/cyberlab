import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out + "/desk", exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
def z(t): return f"{t:%Y-%m-%dT%H:%M:%SZ}"
day = datetime(2027, 7, 12)
def at(h, m=0): return day + timedelta(hours=h, minutes=m)
def some(a=6, b=22): return at(a) + timedelta(seconds=R.randint(0, (b - a) * 3600 - 1))
hexa = lambda n: "".join(R.choice("0123456789abcdef") for _ in range(n))
street = R.sample([f"{net}.{n}" for net in ("192.0.2", "198.51.100", "203.0.113") for n in range(11, 250)], 60)

# 1. The web log. Three visitors walk with dots, and only one brings a file back
plain, coded, walker = street[:3]; log = []
def web(t, ip, page, status, size): log.append((t, f"{z(t)} {ip} GET {page} {status} {size}"))
for _ in range(150):
    page, size = R.choice([("/", 5120), ("/products", 8803), (f"/product?id={R.randint(1, 40)}", 3077), (f"/photo?name=lamp-{R.randint(1, 40)}.jpg", R.randint(31000, 88000)),
                           (f"/photo?name=lamp-{R.randint(1, 40)}..small.jpg", R.randint(5000, 9000)), ("/search?q=50%2F60cm", 2210)])
    web(some(), R.choice(street[5:40]), page, 200, size)
def walk(ip, up, files, good=None):
    t = some(8, 20)
    for n, f in enumerate(files, 2):
        t += timedelta(seconds=R.randint(2, 9)); web(t, ip, f"/photo?name={up * n}{f}", *((200, R.randint(640, 990)) if f == good else (400, 58)))
walk(plain, "../", ["notes.txt", "shop.properties", "backup.zip", "users.csv", "readme.txt"])
walk(coded, "%2e%2e%2f", ["notes.txt", "users.csv", "backup.zip"])
walk(walker, R.choice(["%2e%2e%2f", "..%2f", "%2e%2e/"]), ["notes.txt", "users.csv", "shop.properties"], "shop.properties")
save("web.log", [l for _, l in sorted(log)])

# 2. The forms of the customers, with the page that sent each one
people = "mia sara hugo ines pablo lucia marco elena david julia adam noor kate igor rosa".split()
R.shuffle(people); victim, saved = people[:2]; rows = []
for _ in range(90):
    form = R.choice(["/cart", "/cart", "/review", "/account/address", "/account/email", "/pay"])
    rows.append((some(), R.choice(people), form, "https://pay.lantern.example" if form == "/pay" else "https://www.lantern.example", R.choice([200, 200, 200, 200, 400])))
gift = f"https://www.lantern.example.{R.choice(['summer', 'free', 'win'])}-gifts.example"
rows += [(some(), victim, "/account/email", gift, 200), (some(), saved, "/account/address", gift, 403), (some(), people[2], "/account/email", "https://www.lantern.example", 403)]
save("forms.csv", ["time,customer,form,origin,status"] + [",".join([z(t), *map(str, r)]) for t, *r in sorted(rows)])

# 3. Names at two doors. One address guesses, one sprays, and one only asks who exists
first = "ana leo eva max nora ivan olga luis carla bruno diana felix greta henry irene jonas karen laura mateo nadia oscar petra quim raul sonia tomas ursula victor wanda xavi yara zoe".split()
names = [f"{f}{n}" for f in first for n in ("", 7, 88)]; R.shuffle(names)
brute, spray, asker = street[40:43]; rows = []
t = some(1, 5)
for _ in range(R.randint(70, 90)): t += timedelta(seconds=R.randint(1, 5)); rows.append((t, brute, "/login", names[0], "wrong name or password"))
t = some(1, 5)
for n in names[:R.randint(50, 60)]: t += timedelta(seconds=R.randint(20, 50)); rows.append((t, spray, "/login", n, "wrong name or password"))
t = some(8, 12); asked = R.sample(names, R.randint(46, 58)); real = R.sample(asked, R.randint(9, 17))
for n in asked: t += timedelta(seconds=R.randint(3, 8)); rows.append((t, asker, "/forgot", n, "we have sent you a code" if n in real else "we do not know that name"))
for ip in street[43:]:
    n = R.choice(names)
    if R.random() < .5: rows.append((some(), ip, "/login", n, "wrong name or password"))
    if R.random() < .4: rows.append((some(), ip, "/forgot", n, "we have sent you a code"))
    rows.append((some(), ip, "/login", n, "welcome"))
save("names.csv", ["time,address,page,name,answer"] + [",".join([z(t), *r]) for t, *r in sorted(rows)])

# 4. The shared folder. Nina renames more in the whole day; a program, more in one minute, with the account of a colleague
staff = ["ada", "leo", "nina", "tom", "vera", "iker"]
pcs = dict(zip(staff, R.sample([f"10.13.0.{n}" for n in range(20, 60)], 6)))
owner = R.choice(["tom", "vera", "iker"]); bad = f"10.13.0.{R.randint(61, 99)}"; tag = R.choice(["lampx", "dark", "gone"]); log = []
def smb(t, who, ip, act, f): log.append((t, len(log), f"{z(t)}|{who}|{ip}|{act}|ok|{f}"))
for _ in range(400): w = R.choice(staff); smb(some(7, 18), w, pcs[w], R.choice(["openat", "openat", "pwrite"]), f"{R.choice(['orders', 'invoices', 'suppliers'])}/{R.randint(100, 180)}.odt")
t = at(8, 5)
for i in range(260): t += timedelta(seconds=R.randint(60, 120)); smb(t, "nina", pcs["nina"], "renameat", f"photos/IMG_{4000 + i}.jpg|photos/shelf-{i + 1}.jpg")
t = at(R.randint(11, 15), R.randint(5, 50))
for d in ("invoices", "orders", "suppliers"):
    for i in range(60):
        if i % 4 == 0: t += timedelta(seconds=1)
        f = f"{d}/{100 + i}.odt"; smb(t, owner, bad, "openat", f); smb(t, owner, bad, "renameat", f"{f}|{f}.{tag}")
    smb(t, owner, bad, "pwrite", f"{d}/HOW-TO-GET-YOUR-FILES-BACK.txt")
save("shares.log", [l for *_, l in sorted(log)])

# 5. The programs that started. Two shells of root: one is Ada's, through sudo; the other one climbed
rows = [(1, 0, "root", "systemd")]; pid = 400
def prog(parent, who, name):
    global pid
    pid += R.randint(3, 40); rows.append((pid, parent, who, name)); return pid
sshd, cron = prog(1, "root", "sshd"), prog(1, "root", "cron"); prog(cron, "root", "copies.sh")
helpers = {"photos": "photo-service", "printer": "label-service", "mailer": "mail-service"}
run = {a: prog(1, a, p) for a, p in helpers.items()}; prog(run["mailer"], "mailer", "send-mail"); prog(run["photos"], "photos", "make-small")
climber = R.choice(list(helpers))
def person(w): return prog(prog(sshd, w, "sshd"), w, "bash")
def ada(): b = person("ada"); prog(b, "ada", "ls"); s = prog(prog(b, "root", "sudo"), "root", "bash"); prog(s, "root", "apt")
def climbed(): s = prog(run[climber], climber, "sh"); prog(s, climber, "id"); b = prog(prog(s, "root", "resize-tool"), "root", "bash"); prog(b, "root", "cat")
def leo(): b = person("leo"); prog(b, "root", "passwd"); prog(b, "leo", "nano")
def nina(): b = person("nina"); prog(b, "nina", "less"); prog(b, "nina", "less")
for f in R.sample([ada, climbed, leo, nina], 4): f()
t = at(9); lines = []
for p, parent, who, name in rows: t += timedelta(seconds=R.randint(5, 200)); lines.append(f"{z(t)},{p},{parent},{who},{name}")
save("programs.csv", ["time,pid,parent,account,program"] + lines)

# 6. The table of neighbours, on two days. One computer now answers as the router too
mac = lambda: "52:54:00:" + ":".join(hexa(2) for _ in range(3))
hosts = R.sample(range(20, 200), 12); printer = max(hosts); table = {n: mac() for n in hosts}; router = mac()
table[printer + 1] = table[printer]                                        # the printer has two addresses, on both days
liar, renewed = R.sample([n for n in hosts if n != printer], 2)
def arp(gate, t): return [f"10.13.0.1 dev eth0 lladdr {gate} REACHABLE"] + [f"10.13.0.{n} dev eth0 lladdr {t[n]} {R.choice(['REACHABLE', 'STALE'])}" for n in sorted(t)]
save("neighbours-monday.txt", arp(router, table)); save("neighbours-tuesday.txt", arp(table[liar], {**table, renewed: mac()}))

# 7. Signed commands for the machines of the warehouse. Three get one message twice, and one of the three obeys
word = {"gate": "open", "lift": "up", "crane": "turn", "belt": "start"}
machines = list(word); R.shuffle(machines); obeys, used, late = machines[:3]; msgs = []; number = R.randint(40000, 60000)
for m in machines:
    sent = []
    for _ in range(18): number += R.randint(1, 30); sent.append((some(7, 18), m, number, word[m], hexa(12)))
    msgs += [(*x, "done") for x in sent]; x = R.choice(sent)
    if m == obeys: msgs.append((at(R.randint(25, 28), R.randint(0, 59)), *x[1:], "done"))
    if m == used: msgs.append((x[0] + timedelta(seconds=R.randint(2, 5)), *x[1:], "refused: number already used"))
    if m == late: msgs.append((at(R.randint(49, 52), 7), *x[1:], "refused: too old"))
save("machines.csv", ["time,machine,number,command,signature,answer"] + [",".join([z(t), *map(str, r)]) for t, *r in sorted(msgs)])

# 8. Eight pieces of twelve, without a name
ip = lambda: R.choice(street); t = z(some()); n, h, m, p = R.randint(41000, 59000), hexa(12), mac(), R.randint(700, 900)
pieces = {
 "A": [f"web        {t} {ip()} GET /product?id=7%27 500", "database   syntax error: a text starts at ' and has no end"],
 "B": ["reviews    product 12, 5 stars, and this text:", "           Lovely lamp <script src=\"https://stats-free.example/a.js\"></script>"],
 "C": [f"web        {t} {ip()} GET /manual?file=%2e%2e%2f%2e%2e%2fmail.conf 200"],
 "D": [f"forms      {t} customer {R.choice(people)}, POST /account/phone 200", "           Origin: https://lamp-quiz.example"],
 "E": [f"register   {t} {ip()} ana7    this name is taken", "register   the same address, a second later: ana8    this name is free", "register   (and 300 names more)"],
 "F": ["shares     vera renameat plans/roof.odt|plans/roof.odt.zzz", "shares     vera renameat plans/wall.odt|plans/wall.odt.zzz", "shares     (90 lines more, in the same minute)"],
 "G": [f"programs   pid {p}, parent 1, account scanner, scan-service", f"programs   pid {p + 9}, parent {p}, account root, sh"],
 "H": [f"neighbours 10.13.7.1 is at {m}", f"neighbours 10.13.7.{R.randint(20, 90)} is at {m}", "browser    panel.lantern.example: I do not know who signed this certificate"],
 "I": [f"doors      {t} number {n}, open, signature {h}: done", f"doors      nine hours later: number {n}, open, signature {h}: done"],
 "J": ["vpn        the client offers TLS 1.3 and 1.2: no answer arrives", "vpn        the client offers TLS 1.0: accepted", "vpn        (yesterday, the same client and the same server used TLS 1.3)"],
 "K": ["dns        our resolver says:        shop.lantern.example is 198.51.100.66", "dns        the owner's server says:  shop.lantern.example is 203.0.113.10"],
 "L": [f"kernel     labels[{R.randint(1000, 9000)}]: segfault at 41414141 ip 0000000041414141", "labels     the last label had 5,000 letters. There is room for 64"],
}
chosen = R.sample(list(pieces), 8)
for i, k in enumerate(chosen, 1): save(f"desk/{i}.txt", pieces[k])

print(f"walk={walker}\nstranger={victim}\nnames={len(real)}\nfolder={bad}\nclimb={climber}\nmiddle=10.13.0.{liar}\ntwice={obeys}\neight={''.join(chosen)}")
