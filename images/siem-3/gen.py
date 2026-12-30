"""The night of 23 February in five machines and one gate. Writes what OpenSearch has to load, and prints the answers."""
import datetime as dt, json, random, sys
R = random.SystemRandom(); start = dt.datetime(2027, 2, 23, 18)
people = ["ada", "leo", "nina", "tom", "mia", "hugo", "vera", "omar", "sara", "ines", "paul", "eva", "karl", "lisa", "max", "anna"]
t = lambda minutes: start + dt.timedelta(seconds=int(minutes * 60) + R.randrange(50))
iso = lambda d: d.strftime("%Y-%m-%dT%H:%M:%SZ")
docs, night = [], 12 * 60
def add(kind, d, action, user, ip): docs.append((f"logs-{kind}", {"@timestamp": iso(d), "host": f"{kind}-1", "event": {"action": action}, "user": {"name": user}, "source": {"ip": ip}}))
inside = lambda: f"10.20.{R.randint(0, 3)}.{R.randint(10, 200)}"

actions = {"web": ["page", "page", "order"], "mail": ["sent", "received", "login-ok"], "files": ["read", "read", "write"], "dc": ["login-ok"], "print": ["printed"]}
dead = R.choice(["web", "mail", "files"]); died = R.uniform(4.6, 7.4) * 60
for kind, what in actions.items():
    end = died if kind == dead else night - 1
    for _ in range({"web": 500, "mail": 260, "files": 300, "dc": 240, "print": 14}[kind]): add(kind, t(R.uniform(0, end - 1)), R.choice(what), R.choice(people), inside())
    add(kind, t(end - R.uniform(0, 3)), what[0], R.choice(people), inside())  # the printer says little, and it is alive

# The gate of Vienna writes the time of its wall: one hour more than UTC in winter
door = []
def gate(d, action, user, ip):
    wall = d + dt.timedelta(hours=1)
    door.append({"received": iso(d + dt.timedelta(seconds=1)), "host": "gate-1", "message": f"{wall:%Y-%m-%d %H:%M:%S} gate {action} user={user} from={ip} port={R.randint(1025, 65000)}"})
homes = {p: f"{R.choice(['203.0.113', '192.0.2'])}.{i + 20}" for i, p in enumerate(people)}
for _ in range(210):
    p, d = R.choice(people), t(R.uniform(0, night - 5))
    if R.random() < .3: gate(d, "login-failed", p, homes[p])
    gate(d + dt.timedelta(seconds=20), "login-ok", p, homes[p])
net = "198.51.100"; hosts = R.sample(range(2, 250), 15); who = R.sample(people, 15); thief = R.choice(who[4:12]); at = R.uniform(4.2, 5.8) * 60
for i, (h, p) in enumerate(zip(hosts, who)): gate(t(at + (i - who.index(thief)) * 3), "login-ok" if p == thief else "login-failed", p, f"{net}.{h}")
did, later = R.sample(["user-created", "group-added", "password-changed", "backup-deleted"], 2)
docs = [x for x in docs if not (x[0] == "logs-dc" and x[1]["user"]["name"] == thief)]
add("dc", t(night - 3), "login-ok", next(p for p in people if p != thief), inside())  # the controller talks until the end
add("dc", t(at + 5), did, thief, "10.20.9.9"); add("dc", t(at + 65), later, thief, "10.20.9.9")
for _ in range(9): add("dc", t(R.uniform(0, night - 5)), R.choice(["user-created", "group-added", "password-changed", "backup-deleted"]), R.choice(["ada", "hugo"] if thief not in ("ada", "hugo") else ["leo", "tom"]), inside())
strange = ["restarted reason=update", "disk 91% full", "clock not in agreement with its neighbour", "certificate ends in 20 days"]
odd = R.randint(5, 13)
for _ in range(odd):
    d = t(R.uniform(0, night - 5)); door.append({"received": iso(d), "host": "gate-1", "message": f"{d + dt.timedelta(hours=1):%Y-%m-%d %H:%M:%S} gate: {R.choice(strange)}"})
door.sort(key=lambda x: x["received"]); docs.sort(key=lambda x: x[1]["@timestamp"])
with open("/run/lab/bulk", "w") as f:
    for index, d in docs + [("door", d) for d in door]: f.write(json.dumps({"index": {"_index": index}}) + "\n" + json.dumps(d) + "\n")
open("/run/lab/case", "w").write(f"{len(door)};{odd};{thief}\n")
print(f"dead={dead}-1\nodd={odd}\nthief={thief}\ndid={did}")
