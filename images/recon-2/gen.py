import base64, os, random, struct, sys
from datetime import date, timedelta
here = os.path.dirname(os.path.abspath(__file__))
out = sys.argv[1]; os.makedirs(f"{out}/website", exist_ok=True); os.chdir(out)
R = random.SystemRandom()

# --- the people, and the way in which this company makes the user names
firsts = R.sample(["Marta", "Hugo", "Nina", "Oscar", "Vera", "Pablo", "Irene", "Tomas", "Julia", "Bruno"], 6)
lasts = R.sample(["Vega", "Soler", "Campos", "Luna", "Ferrer", "Prado", "Rios", "Marin", "Costa", "Navarro"], 6)
user = R.choice([lambda f, l: f"{f[0]}.{l}", lambda f, l: f"{f}.{l[0]}", lambda f, l: f"{l}{f[0]}", lambda f, l: f"{f}_{l[:3]}"])
login = [user(f, l).lower() for f, l in zip(firsts, lasts)]
jobs = ["Director", "Shop window and photos", "Prices", "Workshop", "Deliveries", "Customers"]
boss, photographer, prices, workshop = 0, 1, 2, 3

# --- photos: a JPEG is a row of pieces, and one of them (Exif) is a small table with the data of the camera
def exif(texts, taken, place=None):
    def table(rows, start):
        rows.sort(); body = struct.pack("<H", len(rows)); extra = b""; at = start + 2 + 12 * len(rows) + 4
        for tag, kind, count, data in rows:
            if len(data) <= 4: body += struct.pack("<HHI", tag, kind, count) + data.ljust(4, b"\0")
            else: body += struct.pack("<HHII", tag, kind, count, at + len(extra)); extra += data + b"\0" * (len(data) % 2)
        return body + struct.pack("<I", 0) + extra
    text = lambda tag, s: (tag, 2, len(s) + 1, s.encode() + b"\0")
    number = lambda tag, n: (tag, 4, 1, struct.pack("<I", n))
    def angle(tag, v): return (tag, 5, 3, struct.pack("<6I", v[0], 1, v[1], 1, v[2], 1))
    main = [text(t, s) for t, s in texts.items()]
    more = table([text(0x9003, taken)], 0)
    size = len(table(main + [number(0x8769, 0)] + ([number(0x8825, 0)] if place else []), 8))
    rows = main + [number(0x8769, 8 + size)]
    if place: rows.append(number(0x8825, 8 + size + len(more)))
    data = table(rows, 8) + table([text(0x9003, taken)], 8 + size)
    if place: data += table([(0, 1, 4, b"\2\3\0\0"), text(1, "N"), angle(2, place[0]), text(3, "W"), angle(4, place[1])], 8 + size + len(more))
    data = b"Exif\0\0II*\0" + struct.pack("<I", 8) + data
    return b"\xff\xe1" + struct.pack(">H", len(data) + 2) + data

# Both places are in the middle of the sea, so that nobody lives there.
shop = lambda: ((44, 12, R.randint(10, 12)), (5, 31, R.randint(40, 42)))
home = ((44, R.randint(18, 27), R.randint(0, 59)), (5, R.randint(2, 19), R.randint(0, 59)))
pictures = dict(l.split() for l in open(f"{here}/pictures.txt"))
names = ["reading-lamp", "storm-lamp", "compass", "pocket-compass", "barometer", "wall-barometer"]
kinds = ["none", "none", "shop", "shop", "shop", "home"]
while kinds[2] == "none": R.shuffle(kinds)      # the lesson opens compass.jpg as an example
phone = R.choice([("Quay", "Quay 9"), ("Orbit", "Orbit Mini"), ("Nimbus", "Nimbus X2")])
day = date(2027, 4, 1)
for name, kind in zip(names, kinds):
    photo = base64.b64decode(pictures[name.split("-")[-1]])
    if kind != "none":
        when = f"{(day - timedelta(days=R.randint(3, 60))).strftime('%Y:%m:%d')} {R.randint(20, 22) if kind == 'home' else R.randint(10, 18)}:{R.randint(10, 59)}:{R.randint(10, 59)}"
        photo = photo[:2] + exif({0x010F: phone[0], 0x0110: phone[1], 0x013B: f"{firsts[photographer]} {lasts[photographer]}"}, when, home if kind == "home" else shop()) + photo[2:]
    open(f"website/{name}.jpg", "wb").write(photo)

# --- two documents, with the user who made each one
def pdf(name, title, author, program, lines):
    show = "BT /F1 14 Tf 60 780 Td 22 TL " + " ".join(f"({l}) Tj T*" for l in [title, ""] + lines) + " ET"
    parts = ["<< /Type /Catalog /Pages 2 0 R >>", "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
             "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>",
             f"<< /Length {len(show)} >>\nstream\n{show}\nendstream", "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
             f"<< /Title ({title}) /Author ({author}) /Creator ({program}) >>"]
    body, at = "%PDF-1.4\n", []
    for i, p in enumerate(parts, 1): at.append(len(body)); body += f"{i} 0 obj\n{p}\nendobj\n"
    start = len(body)
    body += f"xref\n0 {len(parts) + 1}\n0000000000 65535 f \n" + "".join(f"{a:010d} 00000 n \n" for a in at)
    body += f"trailer\n<< /Size {len(parts) + 1} /Root 1 0 R /Info 6 0 R >>\nstartxref\n{start}\n%%EOF\n"
    open(f"website/{name}", "w").write(body)
office = f"Harbour Office {R.randint(11, 14)}.{R.randint(0, 9)}"
pdf("prices.pdf", "Prices of this spring", login[prices], office, [f"Reading lamp: {R.randint(30, 39)} euros", f"Storm lamp: {R.randint(41, 59)} euros"])
pdf("repairs.pdf", "How we repair your compass", login[workshop], office, ["Bring it on a Tuesday.", "It is ready on Friday."])

# --- the pages, with the notes that the web team writes to itself
def page(name, title, body):
    open(f"website/{name}", "w").write(f'<!doctype html>\n<html lang="en">\n<title>{title}</title>\n<h1>{title}</h1>\n{body}\n</html>\n')
extension = R.randint(201, 289)
notes = [f"<!-- {firsts[workshop]} is on holiday until the 14th, nobody looks at the alarm of the workshop -->",
         f"<!-- if this breaks again: call {firsts[photographer]}, extension {extension}, and say that you are from the web company -->",
         f"<!-- wifi for the tablets of the shop: harbour{R.randint(1000, 9999)} -->"]
R.shuffle(notes)
page("index.html", "Lantern Supplies", f'<p>Lamps and tools for the sea.</p>\n{notes[0]}\n<p><a href="/team.html">The team</a> <a href="/contact.html">Where we are</a></p>')
people = [f"<li>{f} {l}, {j}</li>" for f, l, j in zip(firsts, lasts, jobs)]
page("team.html", "The team", "<ul>\n" + "\n".join(people) + f"\n</ul>\n{notes[1]}")
page("contact.html", "Where we are", f"{notes[2]}\n<p>Harbour street 4, from ten to eight.</p>")

# --- what other people show about the company
known = ["www", "shop", "mail", "vpn"]
unknown = f"{R.choice(['old-shop', 'test', 'backup', 'demo', 'intranet'])}-{R.randint(2018, 2023)}"
rows = []
for n in known + [unknown]:
    d = day - timedelta(days=R.randint(1, 80))
    for _ in range(R.randint(5, 8)): rows.append((d, n)); d -= timedelta(days=R.randint(58, 62))
open("certificates.txt", "w").write("".join(f"{d} {n}.lantern.example\n" for d, n in sorted(rows)))
open("inventory.txt", "w").write("".join(f"{n}.lantern.example {w}\n" for n, w in zip(known, ["the website", "the orders", "the email", "work from home"])))
open("advert.txt", "w").write(f"""LANTERN SUPPLIES IS LOOKING FOR A TECHNICIAN

You will look after the computers of a shop with six people. We speak English.

You will be alone: our last technician left in January, and since then nobody has installed the updates.
We work with Harbour Office {office.split()[-1]}, a Quaywall firewall (version {R.randint(5, 7)}.{R.randint(0, 9)}), and Windows Server 2012.
Your first task will be to repair the backups, which have not worked since the autumn.

From Monday to Friday, from nine to five. 27,000 euros.
Write to {firsts[boss]} {lasts[boss]}.
""")
print(f"boss={login[boss]}\nhome={names[kinds.index('home')]}.jpg\nunknown={unknown}.lantern.example")
