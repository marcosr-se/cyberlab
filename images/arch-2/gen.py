import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out + "/nights", exist_ok=True); os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
mac = lambda: "02-" + "-".join(f"{R.randint(0, 255):02X}" for _ in range(5))

# Two switches, and what is plugged into each port
people = R.sample("tom leo nina mia vera sara hugo lena paul ines".split(), 7); pcs = ["pc-ada"] + ["pc-" + p for p in people]
servers = ["orders-db", "salaries", "files", "names"]; cams = [f"camera-{i}" for i in range(1, 7)]
kind = {**{p: "office" for p in pcs}, "printer": "office", **{s: "server" for s in servers}, "website": "shop", **{c: "camera" for c in cams}, "wifi-guests": "visitors", "meeting-room": "visitors"}
net = {"office": 10, "server": 20, "shop": 30, "camera": 40, "visitors": 50}; last = {k: 9 for k in net}; ip = {}; hw = {}
for d, k in kind.items(): last[k] += R.randint(1, 7); ip[d] = f"10.13.{net[k]}.{last[k]}"; hw[d] = mac()
save("devices.csv", ["name,what,address,mac"] + [f"{d},{k},{ip[d]},{hw[d]}" for d, k in kind.items() if d != "meeting-room"] + ["meeting-room,visitors,-,-"])
one = servers + ["website", "printer"] + cams[:2] + pcs[:4]; two = cams[2:] + pcs[4:] + ["wifi-guests", "meeting-room"]; R.shuffle(one); R.shuffle(two)
wrong = R.choice(cams[:2]); desk = R.choice(pcs[1:4]); P = []; port = {}
for sw, box in (("sw-1", one), ("sw-2", two)):
    free = sorted(R.sample(range(1, 23), len(box) + 1)); gap = R.randrange(len(box) + 1); box.insert(gap, "nothing")
    for n, d in zip(free, box):
        port[d] = (sw, n); v = 10 if d in ("nothing", "meeting-room") else net[kind[d]]
        P.append(f"{sw},{n},trunk,10 20 30 40 50,{d}" if d == desk else f"{sw},{n},access,{20 if d == wrong else v},{d}")
    if sw == "sw-1": P.append("sw-1,23,trunk,10 20 30 40 50,firewall")
    P.append(f"{sw},24,trunk,{'10 40 50' if sw == 'sw-1' else '10 50'},{'sw-2' if sw == 'sw-1' else 'sw-1'}")
save("ports.csv", ["switch,port,mode,vlan,device"] + P)
save("vlans.txt", ["What Ada wants", "", "VLAN 10  the computers of the office, and the printer", "VLAN 20  the servers", "VLAN 30  the website", "VLAN 40  the cameras", "VLAN 50  the visitors: their Wi-Fi, and the socket of the meeting room", "",
 "A device has one VLAN, on an access port. Only the firewall and the cable between the switches are trunks.", "The firewall is on sw-1, and every device has to get to it: that is where it is decided what may cross.", "A port with nothing in it is off."])

# A week of the server that says who may plug in. In the meeting room, somebody says that they are the printer
week = datetime(2027, 10, 4); L = []; firms = R.sample(["Glow Lighting", "North Glass", "Paper Moon", "Blue Cables", "City Heating", "Clean Desk", "Fast Vans", "Oak Boxes", "Silk Shades", "Green Roof"], 9)
def ask(t, who, d, m, ok=True, why=""): sw, n = port[d]; L.append((t, f"Login {'OK' if ok else 'incorrect' + why}: [{who}] (from client {sw} port {n} cli {m})"))
for day in range(5):
    for d in [p for p in pcs]:
        t = week + timedelta(days=day, hours=8, minutes=R.randint(0, 70), seconds=R.randint(0, 59)); who = d[3:]
        if R.random() < .15: ask(t - timedelta(seconds=40), who, d, hw[d], False, " (mschap: MS-CHAP2-Response is incorrect)")
        ask(t, who, d, hw[d]); ask(t + timedelta(hours=R.randint(3, 6), minutes=R.randint(0, 50)), who, d, hw[d])
    for h in range(7, 21, 2): ask(week + timedelta(days=day, hours=h, minutes=R.randint(0, 9), seconds=R.randint(0, 59)), hw["printer"], "printer", hw["printer"])
slots = [(9, 10), (11, 12), (13, 14), (16, 17), (18, 19)]; B = sorted(R.sample([(d, s) for d in range(5) for s in range(5)], 9)); hit = R.choice([i for i, (d, s) in enumerate(B) if s >= 2] or [8])
for i, (d, s) in enumerate(B):
    a = week + timedelta(days=d, hours=slots[s][0]); guest = mac(); m = lambda x, y: a + timedelta(minutes=R.randint(x, y), seconds=R.randint(0, 59))
    if i == hit: t = m(6, 12); [ask(t + timedelta(seconds=20 * k), guest, "meeting-room", guest, False) for k in range(R.randint(2, 4))]; plug = t + timedelta(minutes=R.randint(4, 8)); ask(plug, hw["printer"], "meeting-room", hw["printer"])
    elif R.random() < .6: ask(m(3, 20), guest, "meeting-room", guest, False)
    if i != hit and R.random() < .6: p = R.choice(pcs); ask(m(1, 30), p[3:], "meeting-room", hw[p])
save("radius.log", [f"{t:%a %b} {t.day:>2} {t:%H:%M:%S %Y} : Auth: ({n}) {x}" for n, (t, x) in enumerate(sorted(L), R.randint(100, 900))])
save("bookings.csv", ["day,from,to,visitors,with"] + [f"{week + timedelta(days=d):%a %b} {(week + timedelta(days=d)).day:>2},{slots[s][0]:02d}:00,{slots[s][1]:02d}:00,{firms[i]},{R.choice(people)}" for i, (d, s) in enumerate(B)])

# Who talked with whom: one line for each direction, and the bytes first
goal = R.choice(["salaries", "orders-db", "files"]); F = []; fl = lambda t, a, b, p, n: F.append(f"{n} {t:%Y-%m-%d %H:%M} {ip.get(a, a)} {ip.get(b, b)} {p}")
for day in range(5):
    for _ in range(90):
        t = week + timedelta(days=day, minutes=R.randint(480, 1140)); d = R.choice(pcs); s, p = R.choice([("files", 443), ("files", 443), ("names", 53)]); n = R.randint(400, 900_000) if p == 443 else R.randint(80, 300)
        fl(t, d, s, p, max(80, n // R.randint(3, 20))); fl(t, s, d, p, n)
    for _ in range(12): t = week + timedelta(days=day, minutes=R.randint(480, 1140)); fl(t, R.choice(pcs), "printer", 9100, R.randint(30_000, 4_000_000)); fl(t, "printer", "names", 53, R.randint(80, 200))
for k, s in enumerate(R.sample([x for x in servers if x != "names"], 3)):
    n = R.randint(6_000_000, 40_000_000) if s == goal else R.randint(200, 900); t = plug + timedelta(minutes=2 + 3 * k); fl(t, "printer", s, 443, max(200, n // 40)); fl(t, s, "printer", 443, n)
for _ in range(4): fl(week + timedelta(days=R.randint(0, 4), hours=2), "files", "198.51.100.20", 443, R.randint(300_000_000, 700_000_000))
R.shuffle(F); save("flows.txt", F)

# The tunnel with the workshop that cuts the glass
h1, h2 = R.sample(["sha256", "sha384", "sha512"], 2); g = R.choice(["ecp256", "ecp384", "modp3072", "modp4096"]); theirs = f"10.{R.randint(60, 99)}"; a, b = R.sample(range(1, 200), 2)
conf = lambda who, peer, pro, esp, lo, re: ["connections {", f"    {who} {{", "        version = 2", f"        remote_addrs = {peer}", f"        proposals = {pro}", "        children {", "            drawings {", "                mode = tunnel",
 f"                esp_proposals = {esp}", f"                local_ts = {lo}", f"                remote_ts = {re}", "            }", "        }", "    }", "}"]
save("ours.conf", ["# Lantern. This is the file that you repair"] + conf("workshop", "203.0.113.77", "aes128-sha1-modp1024", "aes128-sha1", "10.13.20.0/24", f"{theirs}.{a}.0/24"))
save("theirs.conf", ["# The workshop. They have sent it by post, and they cannot change it before January", "# local is their side, and remote is ours"] + conf("lantern", "198.51.100.9", f"3des-sha1-modp1024, aes256-{h1}-{g}", f"3des-sha1, aes256-{h2}", f"{theirs}.{b}.0/24", "10.13.20.0/24"))

# One day at the door of the shop. The WAF does not let anybody from outside ask for /admin
street = lambda n, box=("198.51.100", "203.0.113", "192.0.2"): R.sample([f"{x}.{i}" for x in box for i in range(1, 255)], n)
bad, nosy, bot, *rest = street(90); W = []; pages = ["/", "/lamps", "/lamps/7", "/lamps/12", "/cart", "/contact", "/news"]
for _ in range(420): W.append((R.randint(0, 86399), R.choice(rest), "GET", R.choice(pages), 200))
for _ in range(26): W.append((R.randint(8 * 3600, 18 * 3600), ip[R.choice(pcs)], "GET", R.choice(["/admin", "/admin/orders", "/admin/stock"]), 200))
for x, n in ((nosy, 7), (bot, 11)):
    t = R.randint(3600, 80000)
    for _ in range(n): W.append((t, x, "GET", R.choice(["/admin", "/admin/login", "/administrator", "/old"]), 403)); t += R.randint(1, 40)
    W.append((t + 5, x, "GET", "/%6Famps" if x == nosy else "/ADMIN1", 404))
t = R.randint(3600, 80000)
for x in ["/admin", "/admin/", "/admin/orders"]: W.append((t, bad, "GET", x, 403)); t += R.randint(4, 30)
way = R.choice(["/%61dmin", "/a%64min", "/ad%6Din", "/adm%69n"])
for x in ["", "/orders", "/orders/1", "/orders/2"]: W.append((t, bad, "GET", way + x, 200)); t += R.randint(3, 20)
clock = lambda s: f"{s // 3600:02d}:{s // 60 % 60:02d}:{s % 60:02d}"
save("waf.log", [f"{clock(s)} {a} {m} {p} {c}" for s, a, m, p, c in sorted(W)])

# Four nights of the shop: two quiet ones, one with a lot of customers, and one attack
days = R.sample(range(10, 29), 4); page = R.choice(["/search", "/compare", "/stock", "/filter"]); logs = []
def visit(N, t, a, src, buys):
    N.append((t, a, R.choice(["/", "/lamps/7", "/lamps/12"]), 200, src)); u = t
    for x in ["/style.css", "/photo-7.jpg", "/photo-12.jpg"]: N.append((u + 1, a, x, 200, "shop"))
    for _ in range(R.randint(0, 4)): u += R.randint(8, 90); N.append((u, a, R.choice(["/lamps", "/lamps/3", "/lamps/7", "/news", R.choice(["/search", "/compare", "/stock", "/filter"]) + "?q=lamp"]), 200, "shop"))
    if R.random() < buys: N.append((u + 40, a, "/cart", 200, "shop")); N.append((u + 95, a, "/pay", 200, "shop"))
def quiet(n, robot=0):
    N = []; crowd = street(n)
    for a in crowd: visit(N, R.randint(0, 28000), a, R.choice(["-", "search.example"]), .1)
    r = street(1)[0]
    for k in range(robot): N.append((1000 + 9 * k, r, f"/lamps/{k}", 200, "-"))
    return N
sale = quiet(40); wide = [f"{x}.{y}.{z}" for x in ("198.18", "198.19") for y in range(8) for z in range(1, 255)]
for a in R.sample(wide, 520): visit(sale, int(R.triangular(3000, 24000, 5000)), a, "newsletter.example", .2)
flood = quiet(45); t0 = R.randint(4000, 9000)
for a in R.sample(wide, 480):
    for _ in range(R.randint(5, 8)): t = t0 + R.randint(0, 3600); flood.append((t, a, f"{page}?q={''.join(R.choices('abcdefghijkmnprstuvwz', k=6))}", 200 if t < t0 + 200 else R.choice([503, 503, 503, 200]), "-"))
for d, N in zip(days, [quiet(R.randint(50, 70)), quiet(45, R.randint(1500, 2200)), sale, flood]): save(f"nights/2027-09-{d}.log", [f"{clock(t)} {a} {p} {c} {s}" for t, a, p, c, s in sorted(N)])
print(f"wrong={wrong}\nwho={firms[hit]}\nflow={goal}\npassed={bad}\nnight=2027-09-{days[3]}\npage={page}")
