cd /home/student/audit || exit 1
PYTHONDONTWRITEBYTECODE=1 timeout 60 python3 - <<'T'
import hashlib, json, os, re, shutil, sys, tempfile, time
from urllib.parse import quote, urlencode
work = tempfile.mkdtemp(); shutil.copytree("quay", work + "/quay"); os.chdir(work); sys.path.insert(0, work + "/quay")
def no(text): print(text); shutil.rmtree(work); raise SystemExit(1)
try: import app
except Exception as e: no(f"The program does not start: {type(e).__name__}: {e}")
def go(method, address, form=None, who=None):
    try: s, h, t = app.handle(method, address, urlencode(form or {}), "card=" + who + "." + app.sign(who) if who else "")
    except Exception as e: no(f"{method} {address.split('?')[0]} breaks: {type(e).__name__}: {e}")
    return s, h, t
def get(address, who=None): return go("GET", address, None, who)
def money(who): return int(re.search(r"(-?\d+) euros", get("/account", who)[2])[1])
left = []
def end(good):
    if left: no(f"The honest visits work. Doors still open: {len(left)}, of the {TOTAL} that there were.")
    print(good); shutil.rmtree(work)
TOTAL = 4
if go("POST", "/profile", {"phone": "600111222", "city": "Bueu"}, "alba")[0] != 200 or "600111222" not in get("/account", "alba")[2] or "Bueu" not in get("/account", "alba")[2]: no("A customer cannot change their phone and their city any more.")
if go("POST", "/profile", {"city": "Moana"}, "alba")[0] != 200 or "600111222" not in get("/account", "alba")[2] or "Moana" not in get("/account", "alba")[2]: no("When a customer changes only the city, something goes wrong.")
a = money("alba"); go("POST", "/profile", {"money": "9999", "city": "Vigo"}, "alba"); go("POST", "/profile", {"money = 7777, phone": "1"}, "alba"); go("POST", "/profile", {"MONEY": "8888"}, "alba"); go("POST", "/profile", {"role = 'staff', phone": "1"}, "alba"); go("POST", "/profile", {"passport": "X1"}, "alba")
if money("alba") != a or app.one("SELECT role FROM people WHERE name = 'alba'")[0] != "customer" or app.one("SELECT passport FROM people WHERE name = 'alba'")[0] == "X1": left.append(1)
b = money("boris"); s = go("POST", "/buy", {"trip": "2", "seats": "2"}, "boris")[0]
if s != 200 or money("boris") != b - 48: no("Boris buys two seats of 24 euros, and the sum is not right.")
if go("POST", "/buy", {"trip": "2", "seats": "70"}, "boris")[0] == 200: no("Now somebody can buy without money.")
b = money("boris"); n = app.one("SELECT count(*) FROM tickets")[0]
for x in ("-3", "0", "-1"): go("POST", "/buy", {"trip": "2", "seats": x}, "boris")
if money("boris") != b or app.one("SELECT count(*) FROM tickets")[0] != n: left.append(2)
trip = [{"route": "Vigo - Baiona", "day": "2027-12-20", "price": 11, "seats": 30}]
if go("POST", "/import?format=json", {"list": json.dumps(trip)}, "office-ines")[0] != 200 or "Baiona" not in get("/trips")[2]: no("The office cannot bring the list in JSON any more.")
if go("POST", "/import?format=json", {"list": json.dumps(trip)}, "boris")[0] != 403: no("Now a customer can bring lists.")
import base64, pickle
class Mark:
    def __reduce__(self): return (os.mkdir, (work + "/mark",))
bad = base64.b64encode(pickle.dumps(Mark())).decode()
for x in ("?format=old", "", "?format=json", "?format=pickle"): go("POST", "/import" + x, {"list": bad}, "office-ines")
if os.path.exists(work + "/mark"): left.append(3)
def letter(): return re.search(r"code is (\S+?)\.? It", app.one("SELECT text FROM letters ORDER BY id DESC LIMIT 1")[0])[1]
if go("POST", "/forgot", {"name": "boris"})[0] != 200: no("Nobody can ask for a new password any more.")
code = letter()
if go("POST", "/new", {"name": "boris", "code": code, "password": "a-new-one-1"})[0] != 200 or go("POST", "/login", {"name": "boris", "password": "a-new-one-1"})[0] != 200: no("The code of the letter does not work any more.")
if go("POST", "/new", {"name": "boris", "code": code, "password": "a-new-one-2"})[0] == 200: no("Now the same code works twice.")
import random
go("POST", "/forgot", {"name": "alba"}); now = int(time.time()); code = letter(); guess = set()
for s in range(now - 3, now + 1):
    for q in (random.Random(s), random.Random(str(s))): guess |= {"%010d" % q.randrange(10 ** 10)}
source = re.sub(r"#.*", "", open(work + "/quay/app.py").read())
real = time.time; time.time = lambda: float(now); same = []          # the clock stops: a code that comes from the hour comes out twice
for _ in range(2): go("POST", "/forgot", {"name": "alba"}); same.append(letter())
time.time = real
if code in guess or same[0] == same[1] or len(code) < 8 or re.search(r"\brandom\.(seed|randrange|randint|random|choice|choices|getrandbits)\(", source): left.append(4)
end("Nobody changes what is not theirs, and the four pages go on working.")
T
