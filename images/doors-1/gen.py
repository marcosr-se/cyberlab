import os, random, sys
from datetime import date, datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); monday = date(2027, 11, 8)
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
def at(day, h, m): return datetime(2027, 11, 8 + day, h, m)
ROLES = {"sales": "front-door office-door", "warehouse": "front-door warehouse-door", "design": "front-door office-door workshop-door",
 "computers": "front-door office-door warehouse-door workshop-door server-room", "director": "front-door office-door"}
people = "sara hugo lena paul ines bruno marta noel olga pia raul".split(); R.shuffle(people)
staff = dict(zip(people, ["sales"] * 4 + ["warehouse"] * 3 + ["design"] * 3)); staff.update(nina="sales", tom="warehouse", ada="computers", leo="computers", vera="director")
of = lambda role: [p for p in staff if staff[p] == role]
gone = R.sample(["clara", "diego", "elsa", "fran", "gala"], 2)
numbers = R.sample(range(11, 60), 30); card = {p: f"card-{numbers.pop()}" for p in list(staff) + gone}

# Four things happen. Each one belongs to a different person, so that no question gives the answer of another one
copied = R.choice(of("design")); tail = R.choice(of("sales")); lost = R.choice([p for p in of("sales") + of("warehouse") if p != tail])
extra = R.choice([p for p in of("warehouse") + of("sales") if p not in (tail, lost)])            # has the server room and does not need it
old = card[lost]; new = f"card-{numbers.pop()}"; lost_day = 1
def number(p, day): return new if p == lost and day > lost_day else card[p]

taken, badge, contact, camera = set(), [], [], []
def opens(t, door, cards, seconds=None, seen=None):
    """a door opens once in this minute: with one or more cards, with the button, or with nothing at all"""
    while (t, door) in taken: t += timedelta(minutes=1)
    taken.add((t, door)); w = t.strftime("%Y-%m-%d %H:%M")
    for c, who in cards: badge.append(f"{w} {door} {c} {who} yes")
    contact.append(f"{w} {door} open {seconds or R.randint(4, 11)}s")
    if door == "front-door" and cards and cards[0][0] != "button": camera.append(f"{w} {door} people={seen or len(cards)}")
    return t
def use(t, door, p, **k): return opens(t, door, [(number(p, (t.date() - monday).days), p)], **k)
def leave(t, door, **k): return opens(t, door, [("button", "-")], **k)
def refused(t, door, c, who): badge.append(f"{t:%Y-%m-%d %H:%M} {door} {c} {who} no")

trip = R.sample(of("design"), 3); journeys = {0: trip[0], 1: trip[1], 2: trip[2], 3: trip[0], 4: trip[1]}      # somebody of design goes to the workshop and comes back
copy_day, tail_day, prop_day = R.randint(1, 4), R.randint(0, 4), R.randint(0, 4)
together = R.sample([p for p in of("sales") if p not in (tail, lost)], 2)
for d in range(5):
    here = list(staff); R.shuffle(here)
    pair = d in (0, 2, 3)
    if pair:                                                                        # two people who come in together, each one with a card
        t = opens(at(d, 8, R.randint(5, 50)), "front-door", [(number(p, d), p) for p in together])
        for p in together: use(t + timedelta(minutes=R.randint(1, 3)), "office-door", p)
    for p in here:
        if pair and p in together: continue
        t = use(at(d, 7, 45) + timedelta(minutes=R.randint(0, 85)), "front-door", p, seen=2 if p == tail and d == tail_day else None)
        use(t + timedelta(minutes=R.randint(1, 3)), "warehouse-door" if staff[p] == "warehouse" else "office-door", p)
    for _ in range(9): leave(at(d, 14, 0) + timedelta(minutes=R.randint(0, 40)), "front-door")
    for p in R.sample(here, 6): use(at(d, 15, 0) + timedelta(minutes=R.randint(0, 50)), "front-door", p)
    for _ in range(11): leave(at(d, 18, 0) + timedelta(minutes=R.randint(0, 80)), "front-door")
    for _ in range(4): leave(at(d, R.randint(9, 17), R.randint(0, 59)), "warehouse-door", seconds=R.randint(1500, 2900) if _ == 0 and d == prop_day else None)
    use(at(d, R.randint(9, 17), R.randint(0, 59)), "server-room", R.choice(of("computers")))
    j = journeys[d]; t = use(at(d, 11, 0) + timedelta(minutes=R.randint(0, 40)), "workshop-door", j)          # everybody came in before 09:15
    leave(t + timedelta(minutes=R.randint(40, 70)), "workshop-door")
    if d == copy_day:                                                               # the same number, in two buildings that are 25 minutes away
        t = use(at(d, 16, 0) + timedelta(minutes=R.randint(0, 40)), "front-door", copied)
        t2 = use(t + timedelta(minutes=R.randint(4, 8)), "workshop-door", copied)
        use(t2 + timedelta(minutes=R.randint(3, 6)), "office-door", copied)
        leave(t2 + timedelta(minutes=R.randint(12, 20)), "workshop-door")
use(at(R.randint(0, 3), 23, R.randint(0, 40)), "server-room", "ada")                 # late, and with her card
door = R.choice(["warehouse-door", "workshop-door"]); night = at(R.randint(1, 5), R.randint(1, 4), R.randint(1, 59))
forced = opens(night, door, [], seconds=R.randint(25, 90))

# The visitors: one did not sign and gave the card back, one never left
names = R.sample([("Iris Vidal", "Clear Windows"), ("Oscar Pena", "Fast Lifts"), ("Julia Rey", "Paper and Co"), ("Marc Soler", "Clear Windows"), ("Alba Gil", "Green Plants"), ("Dario Sanz", "Fast Lifts")], 5)
days = [0, 1, 2, 3, 4]; never, forgot = R.sample([1, 2, 3], 2); book = []
hosts = R.sample([p for p in of("sales") + ["vera"] if p not in (tail, lost)], 3)
vcards = [f"visitor-{n}" for n in R.sample(range(1, 7), 5)]
for d, (name, firm) in zip(days, names):
    h = R.choice(hosts); c = vcards[d]
    t = opens(at(d, R.randint(10, 12), R.randint(0, 59)), "front-door", [(number(h, d), h), (c, "visitor")]); use(t + timedelta(minutes=1), "office-door", h)
    end = t + timedelta(minutes=R.randint(35, 80))
    if d != never:
        end = leave(end, "front-door"); badge.append(f"{end:%Y-%m-%d %H:%M} front-door {c} visitor returned")
    else: refused(at(d, 19, R.randint(30, 59)), "server-room", c, "visitor")
    book.append(f"{monday + timedelta(days=d)},{name},{firm},{h},{c},{t:%H:%M},{'' if d in (never, forgot) else end.strftime('%H:%M')}")
save("visitors.csv", ["day,visitor,company,who receives them,card,in,out"] + book)

# The lists that the student puts right
save("people.csv", ["person,role,last day"] + sorted([f"{p},{r}," for p, r in staff.items()] + [f"{p},{R.choice(['sales', 'warehouse'])},{monday - timedelta(days=R.randint(20, 90))}" for p in gone]))
save("roles.csv", ["role,doors"] + [f"{r},{d}" for r, d in ROLES.items()])
rows = [f"{card[p]},{p},{ROLES[r]}{' server-room' if p == extra else ''},on" for p, r in staff.items()] + [f"{new},{lost},{ROLES[staff[lost]]},on"]
shut = R.choice(gone)                                                                # one of the two was closed on the right day, and the other one not
refused(at(R.randint(0, 4), 21, R.randint(5, 55)), "front-door", card[shut], shut)     # somebody tries a card that is off
rows += [f"{card[p]},{p},front-door office-door,{'off' if p == shut else 'on'}" for p in gone]
rows += [f"visitor-{n},visitor,front-door office-door,on" for n in range(1, 7)]
save("badge.log", sorted(badge)); save("contact.log", sorted(contact)); save("camera.log", sorted(camera))
save("cards.csv", ["card,person,doors,state"] + sorted(rows))
save("desk.txt", [f"{monday + timedelta(days=lost_day)}  {lost.capitalize()} has lost {old}, perhaps on the bus. New one: {new}.", f"{monday + timedelta(days=copy_day)}  {copied.capitalize()} asks why the office door says 'welcome back'. I told them that it is a joke of Leo."])
keeps = [p for p in gone if p != shut][0]
kd = R.sample(["front-door", "warehouse-door", "workshop-door"], 3); wh = R.choice(of("warehouse"))
save("keys.csv", ["key,door,person,given,back"] + [f"key-1,{kd[0]},vera,2025-01-10,", f"key-2,{kd[1]},{keeps},2026-03-02,", f"key-3,{kd[2]},{shut},2026-05-20,{monday - timedelta(days=15)}", f"key-4,{kd[2]},{wh},2026-09-01,", "key-5,server-room,ada,2025-01-10,"])
save("locks.csv", ["door,lock"] + [f"{x},ok" for x in ["front-door", "warehouse-door", "workshop-door", "server-room"]])
print(f"forced={forced:%H:%M}\ntail={tail}\ncopied={card[copied]}\nvisitor={names[never][0]}")
