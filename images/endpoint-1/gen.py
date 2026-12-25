import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); day = datetime(2027, 8, 2)
iso = lambda t: t.strftime("%Y-%m-%dT%H:%M:%SZ")
def save(name, lines): os.makedirs(os.path.dirname(name) or ".", exist_ok=True); open(name, "w").write("\n".join(lines) + "\n")
people = "ada omar iker tom leo nina mia vera sara hugo lena paul ines bruno".split(); gone = R.sample(["clara", "diego", "elsa"], 1)[0]
save("people.txt", sorted(people))

# Who has what
nums = R.sample(range(1, 40), len(people) + 9); rows = []; dev = {}
def device(who, kind, enc, seen): n = f"{kind[:3]}-{nums.pop():02d}"; rows.append(f"{n},{kind},{who},{enc},{(day - timedelta(days=seen)).date()}"); return n
for p in people: dev[p] = device(p, "laptop", "no" if p in ("nina", "hugo") else "yes", R.randint(0, 4))
for p in R.sample(people, 8): device(p, "phone", "yes", R.randint(0, 6))
ghost = device(gone, "laptop", "yes", R.randint(190, 260))
R.shuffle(rows); save("inventory.csv", ["device,kind,who,encrypted,seen"] + rows)
save("new-laptop.txt", ["How to prepare a new laptop. Leo, 2024", "", "1. Encrypt the disk. First password, the same one for all: lantern-setup", "2. Add the password of the person.", "3. Add a rescue key, and keep it in the safe.", "4. Write the laptop in inventory.csv."])

# What is on the disk of Nina
word = R.choice(["harbour", "cinder", "anchor", "meadow"]) + "-" + str(R.randint(1000, 9999))
first = "Rosa Pablo Lucia Marco Elena Jon Irene Samuel Alba Nuno".split(); last = "Vidal Costa Prieto Lima Serra Ortiz Pires Navas".split()
save(".nina/customers.csv", ["name,telephone,street"] + [f"{R.choice(first)} {R.choice(last)},+34 600 {R.randint(100, 999)} {R.randint(100, 999)},Example street {R.randint(1, 90)}" for _ in range(120)])
save(".nina/notes.txt", ["Buy the present for Mia.", f"The panel of the shop: user nina, password {word}", "Ask Ada about the holidays."])
save(".nina/letter.txt", ["Dear customer, your lamp left the warehouse this morning."])

# What the program that watches the computers has said this morning
hosts = R.sample(range(10, 60), 5); w = [f"pc-{n}" for n in hosts]
edr = {"real": (w[0], "winword.exe opened a file that came by email, and it started powershell.exe.\n   powershell.exe has written a program into C:\\Users\\Public and has started it.\n   That program has opened 412 files of the shared folder in three minutes."),
 "backup": (w[1], "backup.exe has read 9,120 files and has written 9,120 files that end in .enc.\n   Started by the system at 02:00. The same thing, every night, since March."),
 "scan": (w[2], "nmap.exe has knocked at the doors of 60 computers.\n   Started by ada, in the office. She wrote it in the calendar: Monday, monthly check."),
 "dev": (w[3], "A program that nobody else has, price-test.exe, has started 14 times.\n   It is in the folder of the projects of hugo, who writes our programs. It has not used the network."),
 "update": (w[4], "setup.exe has changed 220 files of Program Files.\n   It is signed by the company that makes the program of the invoices. The other nine computers of accounts did the same.")}
order = list(edr); R.shuffle(order)
save("watcher.txt", [f"{i}. {edr[k][0]}\n   {edr[k][1]}\n" for i, k in enumerate(order, 1)])

# What leaves the office
ours = "ES" + "".join(R.choice("0123456789") for _ in range(22)); number = lambda n: "".join(R.choice("0123456789") for _ in range(n))
t = lambda: day + timedelta(hours=8, minutes=R.randint(0, 560), seconds=R.randint(0, 59))
leak = R.choice([p for p in people if p not in ("ada", "nina")]); L = []
for _ in range(70): L.append((t(), R.choice(people), "email", R.choice(["glass.example", "paper.example", "customer.example"]), R.choice(["Thank you, we have received it.", "The meeting is on Tuesday.", "Here is the drawing of the new lamp.", f"Your order {number(8)} is on its way."])))
for _ in range(9): L.append((t(), R.choice(people), "email", "carrier.example", f"Please pick up the box {number(22)}."))
for _ in range(7): L.append((t(), R.choice(people), "email", "customer.example", f"Pay the invoice to our account {ours}."))
L.append((t(), leak, "web", "my-own-files.example", "salaries.csv: ES" + number(22) + " ES" + number(22) + " ES" + number(22) + " and 11 more"))
save("outgoing.log", [f"{iso(a)} {b} {c} {d} \"{e}\"" for a, b, c, d, e in sorted(L)])

# The shared files, a month of who opens them, and a file that nobody has any reason to open
tree = {"accounts": ["invoices-july.csv", "taxes.txt", "salaries.csv"], "sales": ["offers.txt", "customers.csv", "calls.txt"], "design": ["lamp-12.txt", "colours.txt", "ideas.txt"]}
old = {"accounts": ["invoices-2019.csv"], "sales": ["fair-2018.txt"], "design": ["lamp-03.txt"]}
bait = "files/accounts/passwords-old.txt"
for d in tree:
    for f in tree[d] + old[d]: save(f"files/{d}/{f}", [f"{f}: a paper of the office."])
save(bait, ["Passwords of the office, 2025. Do not share.", "", f"panel  admin  {number(4)}-lamp", f"bank   tom    {number(4)}-glass"])
save("traps.txt", [bait]); thief = R.choice([p for p in people if p not in (leak, "nina")]); F = []
for i in range(30):
    d0 = day - timedelta(days=30 - i)
    for _ in range(R.randint(14, 24)): k = R.choice(list(tree)); F.append((d0 + timedelta(hours=8, minutes=R.randint(0, 560)), R.choice(people), f"files/{k}/{R.choice(tree[k])}"))
    for j, f in enumerate([f"files/{k}/{x}" for k in tree for x in tree[k]] + [bait]): F.append((d0 + timedelta(hours=2, seconds=j * 3), "backup", f))
when = day - timedelta(days=R.randint(1, 4)) + timedelta(hours=21, minutes=R.randint(5, 50))
for j, f in enumerate(["files/sales/customers.csv", bait, "files/accounts/salaries.csv"]): F.append((when + timedelta(seconds=40 * j), thief, f))
save("files.log", [f"{iso(a)} {b} {c}" for a, b, c in sorted(F)])
print(f"ghost={ghost}\nread={word}\nisolate={edr['real'][0]}\nleak={leak}\ntrap={thief}")
