import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]
for d in ("tests", "papers"): os.makedirs(f"{out}/{d}", exist_ok=True)
os.chdir(out)
R = random.SystemRandom()
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
a, b = R.sample(range(22, 60), 2); old, new = f"10.13.20.{a}", f"10.13.20.{b}"

# Who uses the orders. One of them does it once a week, and nobody remembers it
rare = ["accounts-export", "van-routes", "stock-count"]; R.shuffle(rare); forgotten, known, unused = rare
people = "sara hugo lena paul ines bruno".split(); R.shuffle(people)
own = dict(zip(["panel", *rare, "door-cards", "cameras"], people))
P = [("orders-db", "nina", "the database of the orders"), ("shop", "nina", "the website where people buy"), ("labels", "tom", "prints the labels of the boxes. It is from 2009"), ("panel", own["panel"], "shows the orders to the office"),
 ("accounts-export", own["accounts-export"], "sends the sales to the accountant"), ("van-routes", own["van-routes"], "makes the way of the van"), ("stock-count", own["stock-count"], "counts what is left in the warehouse"),
 ("door-cards", own["door-cards"], "opens the doors with a card"), ("cameras", own["cameras"], "keeps what the cameras see")]
save("programs.csv", ["program,owner,what it does"] + [",".join(p) for p in sorted(P)])
week = datetime(2027, 9, 27); C = []
for d in range(7):
    day = week + timedelta(days=d)
    C += [(day + timedelta(minutes=R.randint(420, 1380)), "shop") for _ in range(R.randint(6, 10))]
    if d < 5: C += [(day + timedelta(minutes=R.randint(480, 1080)), R.choice(["labels", "panel"])) for _ in range(6)] + [(day + timedelta(minutes=481), "labels"), (day + timedelta(minutes=543), "panel"), (day + timedelta(minutes=390), known)]
C.append((week + timedelta(days=R.randint(0, 4), minutes=R.randint(300, 370)), forgotten))
save("connections.csv", ["day,time,program"] + [f"{t:%Y-%m-%d},{t:%H:%M},{p}" for t, p in sorted(C)])

# The plan with its minutes, and five moments to do it. Only one obeys the rules and has room for the way back
m = [2, R.randint(6, 11), R.randint(3, 6), R.randint(8, 13), R.randint(9, 14)]; back = R.randint(16, 26); down = sum(m)
save("plan.csv", ["step,minutes,the shop is", "copy the orders to the new machine,45,open", f"close the shop,{m[0]},closed", f"copy the orders of the last hour,{m[1]},closed", f"tell the programs the new address,{m[2]},closed", f"start everything again,{m[3]},closed",
 f"the five checks,{m[4]},closed", "look at it with calm,60,open", f"(only if it goes wrong) the way back,{back},closed"])
up = lambda n: (n + 4) // 5 * 5
good = R.choice(["Thursday 14 October", "Tuesday 19 October", "Wednesday 20 October"]); size = up(down + back) + 10
W = {"good": (good, 360, size), "short": ("Thursday 21 October", 360, down + R.randint(4, back - 5)), "friday": ("Friday 15 October", 1080, 180), "copies": ("Wednesday 27 October", 150, 150), "freeze": ("Tuesday 23 November", 360, 150)}
keys = list(W); R.shuffle(keys); hm = lambda n: f"{n // 60:02d}:{n % 60:02d}"
save("windows.csv", ["letter,day,from,until"] + [f"{x},{W[k][0]},{hm(W[k][1])},{hm(W[k][1] + W[k][2])}" for x, k in zip("ABCDE", keys)])
save("rules-of-changes.txt", ["RULES OF THE CHANGES OF LANTERN", "", "1. Nothing is changed from Friday at 12:00 to Monday at 09:00. Nobody is here to repair it.", "2. Nothing is changed from 15 November to 7 January. We sell half of the year in those weeks.",
 "3. Nothing is changed between 01:00 and 05:00. The copies are running.", "4. The window has room for the work AND for the way back.", "5. During a change, only the people of the request touch the machines, and only what the request says.", "6. During a change, nobody makes another one."])

# Four trials. One of them proves something
orders = R.randint(41000, 58000)
def trial(day, version="4.7", labels="OK", way="OK", n=orders):
    return [f"day:        {day}", f"program:    orders {version}", f"with:       a copy of {n} orders", "", "  the shop sells a lamp        OK", f"  labels prints one            {labels}", "  the panel shows the orders   OK", f"  the number of orders         OK        {n} = {n}", f"  the way back                 {way}"]
T = {"good": trial("2027-10-01", way=f"OK        {back} minutes"), "older": trial("2027-09-22", "4.6", way=f"OK        {back} minutes", n=orders - 900), "failed": trial("2027-09-29", labels="FAILED    it does not connect", way=f"OK        {back} minutes"), "half": trial("2027-09-30", way="not tried")}
tk = list(T); R.shuffle(tk)
for n, k in enumerate(tk, 1): save(f"tests/{n}.txt", [f"TRIAL {n} OF THE CHANGE 118"] + T[k])

save("request.txt", ["CHANGE 118", "", "what:          move orders-db to a new machine", f"address:       from {old} to {new}", "version:       orders 4.7", "why:           the disk of the old machine gives errors, and its Linux gets no more repairs", "who asks:      leo", "who does it:   ada",
 f"way back:      the old machine stays switched on, and nobody touches it. {back} minutes", f"it touches:    shop, labels, panel, {known}", "", "# still empty. Write after the two points", "who says yes:", "who is told:", "downtime:", "window:", "test results:"])
save("notice.txt", ["The shop of Lantern will be closed for some minutes: we change the machine of the orders.", "Orders that are already paid are safe. If something fails, call Ada: 555 0100.", "", "day:", "closed from:", "open again, at the latest:"])

# The firewall. The list for the night has one line less than it needs
M = [("orders-db", old, "the old machine of the orders"), ("orders-db-new", new, "the new machine of the orders"), ("website", "10.13.30.11", "the shop"), ("panel", "10.13.20.70", "the panel"), ("labels-pc", "10.13.60.21", "the computer of the labels in the warehouse"),
 ("jobs", "10.13.20.75", f"where {' and '.join(sorted([forgotten, known]))} live"), ("watcher", "10.13.20.80", "rings the alarm when a machine is ill"), ("copies", "10.13.70.5", "keeps the copies of each night"), ("pc-ada", "10.13.10.12", "the computer of Ada"),
 ("camera-2", "10.13.40.14", "a camera"), ("visitor-1", "10.13.50.33", "the phone of a visitor")]
save("machines.csv", ["name,address,what"] + [",".join(x) for x in M]); ip = {n: i for n, i, _ in M}
F = [("website", "DB", 5432, "the shop"), ("panel", "DB", 5432, "the panel"), ("labels-pc", "DB", 5432, "the labels"), ("jobs", "DB", 5432, "the jobs of the morning"), ("watcher", "DB", 9100, "is it alive?"), ("pc-ada", "DB", 22, "Ada looks after it"), ("DB", "copies", 22, "the copy of each night")]
miss = R.choice([F[2], F[3], F[4], F[6]])
line = lambda f, db: f"allow {db if f[0] == 'DB' else ip[f[0]]} {db if f[1] == 'DB' else ip[f[1]]} {f[2]}   # {f[3]}"
save("allow.txt", ["# FROM, TO, PORT. What is not on this list does not go through.", "", "# the old machine. These lines stay until the last day of the way back"] + [line(f, old) for f in F] + ["", "# the new machine"] + [line(f, new) for f in F if f is not miss])
t0 = datetime(2027, 10, 1, 6, 5); D = [(t0 + timedelta(minutes=7 * k, seconds=R.randint(0, 59)), new if miss[0] == "DB" else ip[miss[0]], new if miss[1] == "DB" else ip[miss[1]], miss[2]) for k in range(4)]
D += [(t0 + timedelta(minutes=R.randint(0, 40), seconds=R.randint(0, 59)), ip[x], new, p) for x, p in (("camera-2", 5432), ("camera-2", 22), ("visitor-1", 5432), ("visitor-1", 22), ("panel", 22))]
save("denied.log", [f"{t:%Y-%m-%d %H:%M:%S} DENY {x} to {y} port {p}" for t, x, y, p in sorted(D)])

# What needs what
one, two = R.sample(["stock", "prices"], 2); three, four = R.sample(["shop", "panel"], 2); five, six = R.sample(["labels", "mailer"], 2)
N = {"orders-db": [], one: ["orders-db"], two: ["orders-db"] + [one] * R.randint(0, 1), three: [two], four: [R.choice([one, two]), three], five: [four], six: [R.choice([three, five]), one], "door-cards": [], "cameras": []}
what = {"orders-db": "keeps the orders", "stock": "says how many are left", "prices": "says what each lamp costs", "shop": "sells", "panel": "shows the orders to the office", "labels": "prints the labels of the boxes", "mailer": "writes to the customer", "door-cards": "opens the doors with a card", "cameras": "keeps what the cameras see"}
names = list(N); R.shuffle(names); save("services.csv", ["service,needs,what it does"] + [f"{n},{' '.join(N[n]) or '-'},{what[n]}" for n in names]); save("order.txt", ["# one service in each line. The first one to start goes first"])

# What happened that morning
shut = 360 + R.randint(1, 5); t = shut; L = []
def say(n, s):
    global t
    t += n; L.append(f"{hm(t)}  {s}")
say(0, "The page says: we are changing a machine, back soon. THE SHOP IS CLOSED."); say(m[1] + 1, f"The orders of the last hour are on the new machine. {orders + 312} here, {orders + 312} there."); say(m[2], "The programs have the new address."); say(m[3] - 1, "Everything is started, in its order.")
say(3, "Check 1, the shop: OK. Check 2, the panel: OK."); say(1, "Check 3, labels: FAILED. The new machine refuses its old encryption."); say(2, "Ada knows why: the exception of the labels is on paper, and not in the settings of the new machine."); say(3, "The exception is written, only for the computer of the labels. Check 3, labels: OK.")
say(2, "Check 4, the number of orders: OK. Check 5, a real purchase: OK."); say(1, "THE SHOP IS OPEN."); say(60, "One hour looking at it. Nothing strange. Ada goes for a coffee.")
save("morning.log", L)
save("closing.txt", ["CHANGE 118, CLOSING", "", "result:", "shop closed at:", "shop open again at:", "real downtime:", "what was different from the plan:", "what is left to do:"])

# The papers. A drawing that writes only the end of each address, and an old ticket that is history
withip = R.sample(["procedure-copies.txt", "procedure-restart.txt", "emergency-card.txt"], 2); at = lambda f: f"orders-db ({old})" if f in withip else "orders-db"
save("papers/drawing.txt", ["THE NETWORK OF LANTERN", "version 7, 2026-03-11, ada", "", "internet ──► [ firewall ] ──┬──► dmz 10.13.30.x        .11 website", "                            │", "                            ├──► servers 10.13.20.x    .70 panel    .75 jobs    .80 watcher", f"                            │                          .{a} orders-db",
 "                            │", "                            ├──► warehouse 10.13.60.x  .21 labels-pc", "                            │", "                            └──► copies 10.13.70.x     .5 copies"])
save("papers/procedure-copies.txt", ["HOW TO CHECK THE COPY OF THE NIGHT", "version 4, 2026-01-20, ada", "", "1. Go into the machine of the copies.", f"2. Look for the file of today of {at('procedure-copies.txt')}.", "3. Open it, and look for the line END.", "4. If it is not there, call Ada."])
save("papers/procedure-restart.txt", ["HOW TO RESTART THE ORDERS", "version 3, 2025-11-04, ada", "", "1. Tell the office. Whoever has an order half written, saves it.", f"2. Go into {at('procedure-restart.txt')} with your own account.", "3. Restart the service, and look at the shop."])
save("papers/emergency-card.txt", ["IF THE SHOP DOES NOT SELL", "version 5, 2026-06-02, tom", "", f"1. Is {at('emergency-card.txt')} alive? The watcher says it.", "2. If it is not, call Ada: 555 0100. At any time."])
save("papers/policy-orders.txt", ["POLICY OF THE ORDERS", "version 2, 2025-09-01, vera", "", "The data of our customers are only seen by whoever needs them for their work.", "They live only on machines that get repairs."])
save("papers/ticket-097.txt", ["CHANGE 097, CLOSED ON 2025-02-18", "version 1, 2025-02-18, ada", "", f"orders-db was installed with the address {old}.", "result: done. Real downtime: 31 minutes."])
print(f"forgotten={forgotten}")
