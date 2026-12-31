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
def order(sort): s, _, t = get("/trips?sort=" + quote(sort)); return s, re.findall(r"<li>(\d+)", t)
if [order(x) for x in ("price", "price DESC", "day", "route")] != [(200, list("31542")), (200, list("24513")), (200, list("54321")), (200, list("51324"))]: no("One of the four links that sort the trips does not work any more: day, price, price DESC, route.")
shapes = [start + end for start in ("", "price*0+", "price *0+", "price *0, ", "day *0, ", "route *0, ") for end in ("(CASE WHEN %s THEN price ELSE -price END)", "iif(%s, price, -price)")]
if any(order(x % a)[1] != order(x % b)[1] for x in shapes for a, b in (("(SELECT count(*) FROM people)>0", "(SELECT count(*) FROM people)<0"), ("1=1", "1=0"))): left.append(1)
if get("/ticket?id=301", "alba")[0] != 200 or get("/ticket?id=302", "boris")[0] != 200: no("A customer cannot see their own ticket any more.")
if get("/ticket?id=302", "office-ines")[0] != 200: no("The people of the office cannot see the tickets any more, and it is their job.")
s, _, t = get("/ticket?id=302", "alba")
if s == 200 or "passport" in t: left.append(2)
for name in ("lost.html", "boats/blue.html", "index.html"):
    if get("/help?name=" + name)[0] != 200: no(f"The page {name} of the help does not open any more.")
open(work + "/quay/pages-old.txt", "w").write("neighbour-" + app.KEY)
if any(app.KEY in get("/help?name=" + quote(n))[2] for n in ("....//key.txt", work + "/quay/key.txt", "..././key.txt", "boats/....//....//key.txt", "../key.txt", "....//pages-old.txt", "../pages-old.txt", work + "/quay/pages-old.txt")): left.append(3)
s, _, t = get("/greeting?trip=2&text=" + quote("{name} sails: {trip.route}"), "alba")
if s != 200 or "alba sails: Vigo - Ons" not in t: no("The cards do not fill in {name} and {trip.route} any more.")
if any(app.KEY in get("/greeting?trip=2&text=" + quote(x), "alba")[2] or "function" in get("/greeting?trip=2&text=" + quote(x), "alba")[2] for x in ("{trip.__init__.__globals__[KEY]}", "{trip.__init__}", "{name.__class__.__len__}{trip.__class__.__init__}")): left.append(4)
if get("/greeting?trip=2&text=" + quote("{trip.route"), "alba")[0] == 500: no("A card with a gap that is not closed breaks the program.")
end("Nobody reads what is not theirs, and the four pages go on working.")
T
