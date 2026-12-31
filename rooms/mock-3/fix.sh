cd /home/student/audit
python3 - <<'T'
p = "quay/app.py"; t = open(p).read()
def r(a, b):
    global t
    assert t.count(a) == 1, a; t = t.replace(a, b)
r('''    if ";" in sort or "--" in sort or "'" in sort: raise''', '''    if sort not in ("day", "price", "price DESC", "route"): raise''')
r('''    if row is None: raise Stop(404, "There is no such ticket")''', '''    if row is None or (row["who"] != who["name"] and who["role"] != "staff"): raise Stop(404, "There is no such ticket")''')
r('''    name = form.get("name", "index.html").replace("../", "")
    path = os.path.join(PAGES, name)
    if not os.path.isfile(path)''', '''    path = os.path.realpath(os.path.join(PAGES, form.get("name", "index.html")))
    if not path.startswith(os.path.realpath(PAGES) + os.sep) or not os.path.isfile(path)''')
r('''    try: text = text.format(name=who["name"], trip=Trip(tuple(row)))
    except (KeyError, IndexError, ValueError, AttributeError): raise Stop(400, "We do not know one of those gaps")
''', '''    text = text.replace("{trip.route}", row["route"]).replace("{name}", who["name"])
''')
r('''if k not in ("name", "password", "salt", "role")}''', '''if k in ("phone", "city")}''')
r('''    trip = one("SELECT * FROM trips WHERE id = ?", form.get("trip", ""))''', '''    if seats < 1: raise Stop(400, "At least one seat")
    trip = one("SELECT * FROM trips WHERE id = ?", form.get("trip", ""))''')
r('''        random.seed(int(time.time()))
        code = "%010d" % random.randrange(10 ** 10)''', '''        code = secrets.token_urlsafe(16)''')
r('''    if form.get("format", "old") == "json": found = json.loads(data)
    else: found = pickle.loads(base64.b64decode(data))''', '''    if form.get("format") != "json": raise Stop(400, "Only JSON")
    found = json.loads(data)''')
r("import base64, hashlib, hmac, html, json, os, pickle, random, sqlite3, time", "import hashlib, hmac, html, json, os, secrets, sqlite3, time")
open(p, "w").write(t)
T
cat > test.py <<'T'
import sys
sys.path.insert(0, sys.argv[1])
import app

def ticket(who, number):
    return app.handle("GET", f"/ticket?id={number}", "", f"card={who}.{app.sign(who)}")[0]

if ticket("alba", 302) == 200: print("Alba reads the ticket of Boris"); sys.exit(1)
if ticket("alba", 301) != 200: print("Alba cannot read her own ticket"); sys.exit(2)
print("Good")
T
