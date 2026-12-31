import hashlib, os, random, shutil, sqlite3, sys
from datetime import datetime, timedelta
out = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); R = random.SystemRandom()
quay = os.path.join(out, "quay"); os.makedirs(os.path.join(quay, "pages/boats")); shutil.copy(os.path.join(here, "app.py"), quay)
def put(name, text): open(os.path.join(out, name), "w").write(text)
put("quay/key.txt", os.urandom(24).hex() + "\n")
put("quay/pages/index.html", "<h1>Help</h1>\n"); put("quay/pages/lost.html", "<h1>Lost things</h1><p>Ask at the pier.</p>\n"); put("quay/pages/boats/blue.html", "<h1>The Blue Quay</h1><p>Two hundred seats.</p>\n")
people = "alba boris carla dario elena fabio greta henry irina jonas".split(); offices = ["office-ines", "office-raul", "office-vera"]
con = sqlite3.connect(os.path.join(quay, "quay.db"))
con.executescript("""CREATE TABLE people (name TEXT PRIMARY KEY, password TEXT, salt TEXT, role TEXT, passport TEXT, phone TEXT, city TEXT, money INTEGER);
CREATE TABLE trips (id INTEGER PRIMARY KEY, route TEXT, day TEXT, price INTEGER, seats INTEGER);
CREATE TABLE tickets (id INTEGER PRIMARY KEY, who TEXT, passport TEXT, trip INTEGER, seats INTEGER);
CREATE TABLE codes (name TEXT, code TEXT, until INTEGER);
CREATE TABLE letters (id INTEGER PRIMARY KEY, name TEXT, text TEXT);""")
passport = {}
for p in people + offices:
    salt = os.urandom(8).hex(); word = {"alba": "alba-7Kp", "boris": "boris-3Wd"}.get(p) or os.urandom(9).hex(); passport[p] = f"X{R.randint(1000000, 9999999)}"
    con.execute("INSERT INTO people VALUES (?, ?, ?, ?, ?, ?, ?, ?)", (p, hashlib.pbkdf2_hmac("sha256", word.encode(), salt.encode(), 20000).hex(), salt, "staff" if p in offices else "customer", passport[p], f"6{R.randint(10000000, 99999999)}", "Vigo", 300))
for i, (route, price) in enumerate([("Vigo - Cangas", 5), ("Vigo - Ons", 24), ("Vigo - Moana", 4), ("Vigo - San Simon", 14), ("Vigo - Bueu", 9)], 1): con.execute("INSERT INTO trips VALUES (?, ?, ?, ?, ?)", (i, route, f"2027-12-{9 - i:02d}", price, 80))
owner = {i: R.choice(people) for i in range(301, 381)}; owner[301] = "alba"; owner[302] = "boris"
for i, p in owner.items(): con.execute("INSERT INTO tickets VALUES (?, ?, ?, ?, ?)", (i, p, passport[p], R.randint(1, 5), R.randint(1, 4)))
con.commit(); con.close()
shutil.copytree(quay, os.path.join(out, "original"))
put("tickets.csv", "ticket,owner\n" + "".join(f"{i},{p}\n" for i, p in owner.items()))

# A month of visits. The user is the one of the card
day = datetime(2027, 11, 1); L = []; home = {p: f"192.0.2.{n}" for p, n in zip(people + offices, R.sample(range(10, 240), 13))}
def v(t, ip, who, method, address, status, size): L.append((t, f"{(day + timedelta(seconds=t)).strftime('%Y-%m-%dT%H:%M:%SZ')} {ip} {who} {method} {address} {status} {size}"))
D = 86400; when = lambda d: d * D + R.randint(8 * 3600, 20 * 3600)
reader, *others = R.sample(people, len(people)); thief, borrowed = f"203.0.113.{R.randint(10, 240)}", R.choice(offices)
for p in people:
    for _ in range(R.randint(6, 9)):
        t = when(R.randint(0, 28)); v(t, home[p], "-", "POST", "/login", 200, 7)
        if R.random() < .2: v(t - 20, home[p], "-", "POST", "/login", 401, 48)
        v(t + 9, home[p], p, "GET", R.choice(["/trips?sort=day", "/trips?sort=price", "/trips?sort=price+DESC", "/trips?sort=route"]), 200, 290)
        for i in R.sample([i for i in owner if owner[i] == p], 1): v(t + 25, home[p], p, "GET", f"/ticket?id={i}", 200, 131)
        if R.random() < .5: v(t + 60, home[p], p, "GET", "/greeting?trip=2&text=See+you+in+%7Btrip.route%7D", 200, 58)
        if R.random() < .3: v(t + 90, home[p], p, "GET", R.choice(["/help?name=lost.html", "/help?name=boats/blue.html"]), 200, 60)
last = R.randint(8, 12)
for d in range(28):
    o = R.choice(offices); t = d * D + 7 * 3600 + R.randint(0, 900); v(t, home[o], "-", "POST", "/login", 200, 7); v(t + 30, home[o], o, "POST", "/import?format=old" if d <= last else "/import?format=json", 200, 13)
# one customer reads the tickets of others. Some are theirs, and some numbers do not exist
t = when(R.randint(6, 25)); seen = R.randint(24, 44); v(t - 30, home[reader], "-", "POST", "/login", 200, 7)
for i in range(340, 340 + seen): v(t, home[reader], reader, "GET", f"/ticket?id={i}", 200 if i in owner else 404, 131 if i in owner else 24); t += R.randint(1, 3)
read = sum(1 for i in range(340, 340 + seen) if i in owner and owner[i] != reader)
# and a stranger, with an account of their own
t = when(R.randint(18, 24)); me = "k" + str(R.randint(100, 999))
v(t, thief, "-", "POST", "/login", 200, 7); v(t + 200, thief, me, "GET", "/help?name=../key.txt", 404, 27); v(t + 420, thief, me, "GET", "/trips?sort=day;", 400, 28)
v(t + 900, thief, me, "GET", "/greeting?trip=1&text=%7Btrip%7D", 200, 78); v(t + 1300, thief, me, "GET", "/greeting?trip=1&text=%7Btrip.__init__.__globals__%5BKEY%5D%7D", 200, 73)
v(t + 2100, thief, borrowed, "GET", "/account", 200, 74); v(t + 2500, thief, borrowed, "POST", "/import?format=old", 500, 24); v(t + 2620, thief, borrowed, "POST", "/import?format=old", 200, 12)
put("access.log", "\n".join(x for _, x in sorted(L)) + "\n")
put("README.txt", """Blue Quay sells tickets for the ferry on its website. This is all that they give us.

  quay/          the program (app.py), its pages, its key and its database. This one is yours to repair
  original/      the same, as it was delivered. Leave it as it is, to compare
  access.log     November: time, address, person of the card, method, page, status, bytes
  tickets.csv    whose each ticket is

  quay-visit GET '/trips?sort=price'              one visit, without any network
  quay-visit POST /login 'name=alba&password=alba-7Kp'
  quay-visit -c 'card=…' GET '/ticket?id=301'     with the card that /login gives you
  quay-visit -a ~/audit/original GET /trips       the same, to the original

Two customers for your tests: alba / alba-7Kp, who has ticket 301, and boris / boris-3Wd, who has ticket 302.
The people of the office have the role "staff". Letters to the customers wait in the table "letters".
""")
print(f"reader={reader}\nread-count={read}\nborrowed={borrowed}\nold={(day + timedelta(days=last)).strftime('%Y-%m-%d')}")
