"""Fills the domain of Marsh with a case that is new at each start, and prints its answers. Works on the database, before samba starts."""
import os, random, string, sys, ldb
from samba.auth import system_session
from samba.credentials import Credentials
from samba.param import LoadParm
from samba.samdb import SamDB

R = random.SystemRandom(); D = sys.argv[1]; os.makedirs(D, exist_ok=True)
lp = LoadParm(); lp.load_default(); c = Credentials(); c.guess(lp)
db = SamDB(url=lp.samdb_url(), session_info=system_session(), credentials=c, lp=lp); base = str(db.domain_dn())
word = lambda: "".join(R.choices(string.ascii_letters + string.digits, k=14)) + "a7-Q"
def save(name, lines): open(os.path.join(D, name), "w").write("\n".join(lines) + "\n")
def change(who, **values):
    m = ldb.Message(db.search(base, expression=f"(sAMAccountName={who})")[0].dn)
    for k, v in values.items(): m[k] = ldb.MessageElement(v, ldb.FLAG_MOD_REPLACE, k)
    db.modify(m)

for ou in ("Office", "Workshop", "Services"): db.create_ou(f"OU={ou},{base}")
people = R.sample(["bea", "colin", "dora", "emil", "fran", "gus", "hana", "ivan", "jon", "kira", "lena", "marc", "nora", "otto"], 10)
notes = ["only in the mornings", "first floor", "has the key of the van", "speaks German"]; key = {}
for i, p in enumerate(people):
    key[p] = word(); db.newuser(p, key[p], userou="OU=" + ("Office" if i % 2 else "Workshop"), description=notes[i] if i < 4 else None)
key["audit"] = "Read-Only-" + str(R.randint(10000, 99999)); db.newuser("audit", key["audit"], userou="OU=Office", description="a visit from Lantern")
db.newuser("ada", word(), userou="OU=Office", description="Lantern, for emergencies"); save("audit.txt", [key["audit"]])
db.setpassword("(sAMAccountName=Administrator)", word())

# The accounts of the programs: one has its password written in the description, and another one does not need the proof
jobs = {"svc-labels": "prints the labels", "svc-copies": "copies of the night", "svc-orders": "website of the orders", "svc-phone": "the telephones"}
told, easy = R.sample(sorted(jobs), 2); secret = R.choice(["Candle", "Bulb", "Socket", "Fuse"]) + "-" + str(R.randint(1000, 9999)) + "-old"
for s, what in jobs.items(): db.newuser(s, secret if s == told else word(), userou="OU=Services", description=f"{what}, pw {secret}" if s == told else what)
change(easy, userAccountControl=str(512 + 4194304))

# A group with an innocent name inside Domain Admins, with one person in it
group = R.choice(["Printers", "Tuesday Team", "Label Machine"]); hidden, slipped, victim, a, b, closed, back = R.sample(people, 7)
for g in ("Printers", "Tuesday Team", "Label Machine"): db.newgroup(g)
for g in ("Printers", "Tuesday Team", "Label Machine"): db.add_remove_group_members(g, [hidden] if g == group else R.sample([p for p in people if p != hidden], 2))
db.add_remove_group_members("Domain Admins", ["ada", group])

db.disable_account(f"(sAMAccountName={closed})")
left = [f"{a},2026-10-{R.randint(10, 28)},", f"{b},2026-11-{R.randint(10, 28)},", f"{closed},2026-09-{R.randint(10, 28)},", f"{back},2026-08-{R.randint(10, 28)},came back on 11 January"]; R.shuffle(left)
save("left.csv", ["name,last day,note"] + left)

# What setup.sh does during the "night": name, password. First a normal evening, and then one password for everybody
evening = [p for p in people if p not in (a, b, closed, victim, slipped)][:3]; night = [(p, key[p]) for p in evening] + [(slipped, "Oops-I-slipped-1"), (slipped, key[slipped])]
doors = [p for p in people if p != closed] + sorted(s for s in jobs if s != easy); R.shuffle(doors)
if doors[-1] == victim or doors[0] == victim: doors.remove(victim); doors.insert(5, victim)
night += [(p, key[p] if p == victim else "Marsh-Winter-2027") for p in doors]
open("/run/lab/night", "w").write("".join(f"{p} {k}\n" for p, k in night))
stamp = lambda who: str(db.search(base, expression=f"(sAMAccountName={who})", attrs=["pwdLastSet"])[0]["pwdLastSet"])
open("/run/lab/case", "w").write(";".join([told, easy, secret, stamp(told), group, hidden, a, b, closed, back]) + "\n")
print(f"told={told}\neasy={easy}\nhidden={hidden}\nvictim={victim}")
