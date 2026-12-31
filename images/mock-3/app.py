"""Blue Quay: tickets for the ferry. Python and SQLite, and nothing else.

handle(method, address, form, cookie) receives a visit and gives back (status, headers, page)."""
import base64, hashlib, hmac, html, json, os, pickle, random, sqlite3, time
from urllib.parse import parse_qsl, urlsplit

HERE = os.path.dirname(os.path.abspath(__file__))
KEY = open(os.path.join(HERE, "key.txt")).read().strip()      # signs the cards. It never leaves this machine
PAGES = os.path.join(HERE, "pages")


class Trip:
    def __init__(self, row):
        self.id, self.route, self.day, self.price, self.seats = row


class Stop(Exception):
    """An answer that ends the visit early: Stop(400, "why")"""


# ---- the database ----
def db():
    con = sqlite3.connect(os.path.join(HERE, "quay.db"))
    con.row_factory = sqlite3.Row
    return con


def one(sql, *values):
    con = db()
    try: return con.execute(sql, values).fetchone()
    finally: con.close()


def rows(sql, *values):
    con = db()
    try: return con.execute(sql, values).fetchall()
    finally: con.close()


def change(sql, *values):
    con = db()
    try:
        with con: return con.execute(sql, values).rowcount
    finally: con.close()


# ---- who is there ----
def scramble(password, salt):
    return hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), 20000).hex()


def sign(name):
    return hmac.new(KEY.encode(), name.encode(), hashlib.sha256).hexdigest()


def person(cookie):
    """The person of the card, or None. The role is read from the database each time."""
    name, _, seal = (cookie or "").replace("card=", "", 1).partition(".")
    if not name or not hmac.compare_digest(seal.encode(), sign(name).encode()): return None
    return one("SELECT * FROM people WHERE name = ?", name)


def member(who):
    if who is None: raise Stop(401, "Log in first")
    return who


def staff(who):
    if member(who)["role"] != "staff": raise Stop(403, "Only for the people of the office")
    return who


# ---- the pages ----
def page(text, status=200, **headers):
    return status, {"Content-Type": "text/html; charset=utf-8", "X-Content-Type-Options": "nosniff", **headers}, text


def login(who, form):
    row = one("SELECT * FROM people WHERE name = ?", form.get("name", ""))
    good = scramble(form.get("password", ""), row["salt"] if row else "nobody")
    if row is None or not hmac.compare_digest(good, row["password"]): raise Stop(401, "That name and that password do not go together")
    return page("Welcome", 200, **{"Set-Cookie": f"card={row['name']}.{sign(row['name'])}; HttpOnly; Secure; SameSite=Lax"})


def trips(who, form):
    """The page has four links: sort=day, sort=price, sort=price DESC and sort=route."""
    sort = form.get("sort", "day")
    if ";" in sort or "--" in sort or "'" in sort: raise Stop(400, "We cannot sort like that")
    found = rows(f"SELECT id, route, day, price, seats FROM trips WHERE seats > ? ORDER BY {sort}, id", 0)
    return page("\n".join(f"<li>{t['id']} {html.escape(t['route'])} {html.escape(t['day'])} {t['price']} euros</li>" for t in found))


def ticket(who, form):
    member(who)
    row = one("SELECT tickets.*, route, day FROM tickets JOIN trips ON trips.id = trip WHERE tickets.id = ?", form.get("id", ""))
    if row is None: raise Stop(404, "There is no such ticket")
    return page(f"<h1>Ticket {row['id']}</h1><p>{html.escape(row['who'])}, passport {html.escape(row['passport'])}</p><p>{html.escape(row['route'])}, {html.escape(row['day'])}, {row['seats']} seats</p>")


def help_page(who, form):
    """For example name=lost.html, or name=boats/blue.html"""
    name = form.get("name", "index.html").replace("../", "")
    path = os.path.join(PAGES, name)
    if not os.path.isfile(path): raise Stop(404, "There is no such page")
    with open(path, encoding="utf-8") as f: return page(f.read())


def greeting(who, form):
    """A card for a friend. In the text, {name} and {trip.route} are filled in by us."""
    member(who)
    row = one("SELECT id, route, day, price, seats FROM trips WHERE id = ?", form.get("trip", "1"))
    if row is None: raise Stop(404, "There is no such trip")
    text = form.get("text", "")
    if len(text) > 200: raise Stop(400, "That is too long for a card")
    try: text = text.format(name=who["name"], trip=Trip(tuple(row)))
    except (KeyError, IndexError, ValueError, AttributeError): raise Stop(400, "We do not know one of those gaps")
    return page(f"<blockquote>{html.escape(text)}</blockquote>")


def account(who, form):
    member(who)
    return page(f"<p>{html.escape(who['name'])}</p><p>phone {html.escape(who['phone'])}</p><p>city {html.escape(who['city'])}</p><p>{who['money']} euros</p>")


def profile(who, form):
    """The form of the page sends phone and city."""
    member(who)
    new = {k: v for k, v in form.items() if k not in ("name", "password", "salt", "role")}
    if not new: raise Stop(400, "There is nothing to change")
    change(f"UPDATE people SET {', '.join(k + ' = ?' for k in new)} WHERE name = ?", *new.values(), who["name"])
    return page("Saved")


def buy(who, form):
    member(who)
    seats = int(form.get("seats", "1"))
    trip = one("SELECT * FROM trips WHERE id = ?", form.get("trip", ""))
    if trip is None: raise Stop(404, "There is no such trip")
    cost = seats * trip["price"]
    con = db()
    try:
        with con:                                              # all of it, or nothing
            if not con.execute("UPDATE trips SET seats = seats - ? WHERE id = ? AND seats >= ?", (seats, trip["id"], seats)).rowcount: raise Stop(409, "There are not so many seats")
            if not con.execute("UPDATE people SET money = money - ? WHERE name = ? AND money >= ?", (cost, who["name"], cost)).rowcount: raise Stop(402, "There is not enough money in your account")
            con.execute("INSERT INTO tickets (who, passport, trip, seats) VALUES (?, ?, ?, ?)", (who["name"], who["passport"], trip["id"], seats))
    finally: con.close()
    return page(f"Bought: {seats} seats, {cost} euros")


def forgot(who, form):
    """Writes a letter with a code. It says the same when there is no such person."""
    row = one("SELECT * FROM people WHERE name = ?", form.get("name", ""))
    if row:
        random.seed(int(time.time()))
        code = "%010d" % random.randrange(10 ** 10)
        change("DELETE FROM codes WHERE name = ?", row["name"])
        change("INSERT INTO codes VALUES (?, ?, ?)", row["name"], hashlib.sha256(code.encode()).hexdigest(), int(time.time()) + 900)
        change("INSERT INTO letters (name, text) VALUES (?, ?)", row["name"], f"Your code is {code}. It works for 15 minutes.")
    return page("If we know you, there is a letter for you")


def renew(who, form):
    name, code, password = form.get("name", ""), form.get("code", ""), form.get("password", "")
    if len(password) < 8: raise Stop(400, "At least 8 letters")
    if not change("DELETE FROM codes WHERE name = ? AND code = ? AND until > ?", name, hashlib.sha256(code.encode()).hexdigest(), int(time.time())): raise Stop(400, "That code does not work")
    salt = os.urandom(8).hex()
    change("UPDATE people SET password = ?, salt = ? WHERE name = ?", scramble(password, salt), salt, name)
    return page("Your password is new")


def bring(who, form):
    """The list of trips of the other companies: format=json, or format=old for the program of before."""
    staff(who)
    data = form.get("list", "")
    if len(data) > 20000: raise Stop(413, "That list is too long")
    if form.get("format", "old") == "json": found = json.loads(data)
    else: found = pickle.loads(base64.b64decode(data))
    for t in found: change("INSERT INTO trips (route, day, price, seats) VALUES (?, ?, ?, ?)", str(t["route"]), str(t["day"]), int(t["price"]), int(t["seats"]))
    return page(f"{len(found)} trips more")


DOORS = {("GET", "/trips"): trips, ("GET", "/ticket"): ticket, ("GET", "/help"): help_page, ("GET", "/greeting"): greeting, ("GET", "/account"): account,
         ("POST", "/login"): login, ("POST", "/profile"): profile, ("POST", "/buy"): buy, ("POST", "/forgot"): forgot, ("POST", "/new"): renew, ("POST", "/import"): bring}


def handle(method, address, form="", cookie=""):
    where = urlsplit(address)
    door = DOORS.get((method, where.path))
    try:
        if door is None: raise Stop(404, "There is nothing here")
        return door(person(cookie), {**dict(parse_qsl(where.query)), **dict(parse_qsl(form))})
    except Stop as why: return page(html.escape(why.args[1]), why.args[0])
    except Exception as e:                                     # the visitor sees nothing. The office does
        with open(os.path.join(HERE, "errors.log"), "a") as f: f.write(f"{method} {where.path} {type(e).__name__}: {e}\n")
        return page("Something has gone wrong", 500)
