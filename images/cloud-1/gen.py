"""Invents the cloud of Lantern, with its people, its buckets and a month of calls, and prints the answers. Nothing in it is real."""
import json, os, random, sys
from datetime import datetime, timedelta
from pathlib import Path
here = Path(__file__).resolve().parent; sys.path.insert(0, str(here))
import nube
home = Path(sys.argv[1]); state_dir = Path(sys.argv[2]) if len(sys.argv) > 2 else home / ".nube"
R = random.SystemRandom()
ACCOUNT = "111122223333"
word = lambda n: "".join(R.choice("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567") for _ in range(n))
secret = lambda: "".join(R.choice("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") for _ in range(40))
stamp = lambda t: t.strftime("%Y-%m-%d %H:%M:%S")
def day(back, hour=None): return datetime(2026, 12, 23, R.randint(8, 18) if hour is None else hour, R.randint(0, 59), R.randint(0, 59)) - timedelta(days=back)

policy = lambda *statements: {"Version": "2012-10-17", "Statement": list(statements)}
def allow(action, resource, sid=None, **more): return {**({"Sid": sid} if sid else {}), "Effect": "Allow", **more, "Action": action, "Resource": resource}
def deny(action, resource, sid=None, **more): return {**allow(action, resource, sid, **more), "Effect": "Deny"}
s3 = lambda bucket, path="": f"arn:aws:s3:::{bucket}" + (f"/{path}" if path else "")

# ---- the buckets ----
site, shops, photos = R.sample(["lantern-window", "lantern-catalogue", "lantern-showroom", "lantern-outlet"], 3)
star, other, what = R.choice([("lantern-shop", "lantern-shoplifting", "cameras"), ("lantern-fair", "lantern-fairness", "complaints"),
                              ("lantern-lab", "lantern-labour", "contracts"), ("lantern-part", "lantern-partners", "deals")])
buckets = {}
def bucket(name, files, rule=None, when=lambda name: day(R.randint(2, 200))):
    buckets[name] = {"created": stamp(day(R.randint(300, 1100))), "policy": rule, "objects": {k: {"time": stamp(when(k)), "text": t if t.endswith("\n") else t + "\n"} for k, t in sorted(files.items())}}

# The orders of each morning of the last month. The new ones of today come after them.
last, month = 10120, []
for back in range(33, 0, -1):
    month.append((back, []))
    for _ in range(R.randint(3, 9)): last += R.randint(1, 2); month[-1][1].append(last)
numbers = sorted(R.sample(range(last + 1, last + 9), 3))
people = R.sample([("Pere Vidal", "Harbour Street 4"), ("Ines Prado", "Mill Road 19"), ("Bruno Sala", "North Square 2"), ("Olga Rius", "Station Road 31"), ("Hugo Lago", "Lime Street 8")], 3)
bucket("lantern-orders", {**{f"new/{n}.json": json.dumps({"number": n, "name": p[0], "street": p[1]}) for n, p in zip(numbers, people)},
    **{f"cards/{n}.json": json.dumps({"number": n, "paid_with": "a card that ends in " + str(R.randint(1000, 9999))}) for n in [x for _, orders in month for x in orders] + numbers}},
    policy(deny("s3:*", [s3("lantern-orders"), s3("lantern-orders", "*")], "OnlyEncrypted", Principal="*", Condition={"Bool": {"aws:SecureTransport": "false"}})),
    lambda name: day(next((back + 1 for back, orders in month if int(name[-10:-5]) in orders), 1), 19))
bucket("lantern-reports", {"2026-10.csv": "number\n9870", "2026-11.csv": "number\n10034", "2026-12.csv": "number\n10120"}, when=lambda name: datetime(2026, int(name[5:7]), 1, 6, 0, R.randint(10, 50)))
key, old = "NKEY" + word(16), secret()
settings = f"""# Settings of the program that prints the labels
orders  = lantern-orders
reports = lantern-reports

# The key of the user "labels", since 2023
key_id  = {key}
secret  = {old}
"""
leak = R.choice(["old", "backup", "tests"]) + "/" + R.choice(["labels-settings.ini", "settings-copy.ini", "settings-2025.ini"])
drafts = R.sample(["january-prices.txt", "new-lamp-names.txt", "letter-to-customers.txt", "black-friday.txt"], 2)
bucket(site, {"public/index.html": "<h1>Lantern</h1><p>Lamps since 1987.</p>", "public/style.css": "h1 { color: orange }", "public/img/lamp.svg": "<svg></svg>",
    **{f"drafts/{d}": "Not published yet." for d in drafts}, leak: settings},
    policy(allow(["s3:GetObject", "s3:ListBucket"], [s3(site), s3(site, "*")], "Website", Principal="*")))
bucket(shops, {"prices-for-shops.csv": "lamp;price\ndesk;14\nfloor;31"},
    policy(allow("s3:GetObject", s3(shops, "*"), "OnlyFromTheOffice", Principal="*", Condition={"IpAddress": {"aws:SourceIp": "192.0.2.0/24"}})))
bucket(photos, {"2025/fair-01.txt": "(a photo)", "2026/fair-02.txt": "(a photo)"},
    policy(allow("s3:GetObject", s3(photos, "*"), "ForTheWebTeam", Principal={"AWS": f"arn:aws:iam::{ACCOUNT}:role/web-editor"})))
bucket(star, {"list.txt": "What Sara works with."}); bucket(other, {f"{what}-2026.txt": "Only for the managers."})

# ---- the policy with a Deny: how many files can Omar read? ----
allowed, closed = R.sample(["menus", "plans", "photos", "holidays"], 2)
files = {f"{allowed}/{n}.txt" for n in R.sample(["monday", "tuesday", "friday", "summer", "winter"], R.randint(2, 4))}
files |= {f"{closed}/{n}.txt" for n in R.sample(["monday", "tuesday", "friday", "summer"], 2)}
files |= {f"contracts/{n}.txt" for n in ["omar"] + R.sample(["ada", "leo", "sara", "mia"], R.randint(1, 3))}
files |= {f"archive/2026-{m}.txt" for m in R.sample(["01", "03", "06", "09"], R.randint(1, 3))} | {f"archive/2025-{m}.txt" for m in R.sample(["02", "05", "11"], R.randint(1, 2))}
bucket("lantern-office", {f: f"The file {f}" for f in files})
omar = policy(allow("s3:GetObject", [s3("lantern-office", f"{allowed}/*"), s3("lantern-office", "archive/2026*"), s3("lantern-office", "contracts/*")], "Read"),
              deny("s3:*", s3("lantern-office", "contracts/*"), "NoContracts"),
              allow("s3:GetObject", s3("lantern-office", "contracts/omar.txt"), "ButMine"))
# ---- the people and the programs ----
def user(name, rule, **keys): return {"id": "NUSR" + word(16), "created": stamp(day(R.randint(300, 900))), "policies": {name: rule}, "keys": keys}
def role(name, rule, trust): return {"id": "NROL" + word(16), "created": stamp(day(R.randint(6, 400))), "policies": {name: rule},
                                     "trust": policy({"Effect": "Allow", "Principal": trust, "Action": "sts:AssumeRole"})}
machines, office = {"Service": "ec2.amazonaws.com"}, {"AWS": f"arn:aws:iam::{ACCOUNT}:root"}
folder = R.choice(["copies", "rejected", "temporary", "duplicates"])
users = {"leo": user("leo", policy(allow(["s3:GetObject", "s3:PutObject"], s3(photos, "*")), allow("s3:DeleteObject", s3(photos, folder + "/*")))),
         "sara": user("sara", policy(allow("s3:ListBucket", f"arn:aws:s3:::{star}*"), allow("s3:GetObject", f"arn:aws:s3:::{star}*/*"))),
         "omar": user("omar", omar),
         "labels": user("labels", policy(allow("s3:*", "*")), **{key: {"secret": old, "status": "Active", "created": "2023-03-02 09:14:20"}})}
users["labels"]["created"] = "2023-03-02 09:13:41"
roles = {"technician": role("technician", policy(allow("*", "*")), office),
         "web-editor": role("web-editor", policy(allow(["s3:GetObject", "s3:PutObject", "s3:DeleteObject"], s3(site, "*")), allow("s3:ListBucket", s3(site))), office),
         "labels": role("labels", policy(allow("s3:*", "*")), machines)}

# ---- a month of calls ----
server, stranger = f"198.51.100.{R.randint(10, 99)}", f"203.0.113.{R.randint(10, 240)}"
desk = {n: f"192.0.2.{i}" for n, i in zip(["leo", "sara", "omar", "editor"], R.sample(range(5, 250), 4))}
calls = []
def call(t, address, who, action, where, result="ok"): calls.append((t, f"{t:%Y-%m-%dT%H:%M:%SZ} {address} {who} {action} {where} {result}"))
sec = lambda n: timedelta(seconds=n)
for back, orders in month:
    t = day(back, 6).replace(minute=0, second=R.randint(1, 5)); call(t, server, "user/labels", "s3:ListBucket", s3("lantern-orders"))
    for number in orders:
        t += sec(R.randint(1, 3))
        call(t, server, "user/labels", "s3:GetObject", s3("lantern-orders", f"new/{number}.json")); call(t + sec(1), server, "user/labels", "s3:PutObject", s3("lantern-orders", f"labels/{number}.txt"))
    if t.day == 1: call(t + sec(4), server, "user/labels", "s3:PutObject", s3("lantern-reports", f"{t:%Y-%m}.csv"))
    for _ in range(R.randint(18, 30)): call(day(back, R.randint(0, 23)), f"198.18.{R.randint(0, 255)}.{R.randint(1, 254)}", "nobody", "s3:GetObject", s3(site, R.choice(["public/index.html", "public/style.css", "public/img/lamp.svg"])))
    for _ in range(R.randint(0, 3)): call(day(back), desk["editor"], "role/web-editor", *R.choice([("s3:PutObject", s3(site, "public/index.html")), ("s3:PutObject", s3(site, "drafts/" + drafts[0])), ("s3:GetObject", s3(site, "drafts/" + drafts[1])), ("s3:ListBucket", s3(site))]))
    for n in ("leo", "sara", "omar"):
        if R.random() < .5: call(day(back), desk[n], "user/" + n, "s3:GetObject", s3(*{"leo": (photos, "2026/fair-02.txt"), "sara": (star, "list.txt"), "omar": ("lantern-office", min(f for f in files if f.startswith(allowed)))}[n]))
night = R.randint(4, 12); t = day(night, 3)
for action, where in [("s3:ListBucket", s3(site)), ("s3:GetObject", s3(site, "drafts/" + drafts[0])), ("s3:GetObject", s3(site, leak))]: call(t, stranger, "nobody", action, where); t += sec(R.randint(5, 40))
t += sec(R.randint(200, 900))
call(t, stranger, "user/labels", "s3:ListAllMyBuckets", "arn:aws:s3:::*"); t += sec(9)
call(t, stranger, "user/labels", "iam:CreateUser", f"arn:aws:iam::{ACCOUNT}:user/backup", "AccessDenied"); t += sec(14)
for b in ("lantern-orders", other): call(t, stranger, "user/labels", "s3:ListBucket", s3(b)); t += sec(R.randint(3, 20))
for n in sorted((x for back, orders in month if back > night for x in orders), reverse=True)[:R.randint(9, 16)]: call(t, stranger, "user/labels", "s3:GetObject", s3("lantern-orders", f"cards/{n}.json")); t += sec(1)
call(t, stranger, "user/labels", "s3:GetObject", s3(other, f"{what}-2026.txt"))
bucket("lantern-trail", {"calls.log": "\n".join(x for _, x in sorted(calls))})

# ---- the files ----
machine, mine, mine_secret, token = "i-0" + "".join(R.choice("0123456789abcdef") for _ in range(16)), "NTMP" + word(16), secret(), secret()
state = {"account": ACCOUNT, "stolen": [key, old], "buckets": buckets, "users": users, "roles": roles, "here": machine, "instances": {machine: {"name": "labels-1", "address": server, "role": None}},
         "sessions": {mine: {"secret": mine_secret, "token": token, "role": "technician", "name": "student"}}}
state_dir.mkdir(parents=True, exist_ok=True); (state_dir / "state.json").write_text(json.dumps(state))
(home / ".cloud").mkdir(); (home / ".cloud/credentials").write_text(f"# From your login of this morning. It stops working tonight.\n[default]\ncloud_access_key_id = {mine}\ncloud_secret_access_key = {mine_secret}\ncloud_session_token = {token}\n")
(home / "labels").mkdir(); (home / "labels/settings.ini").write_text(settings); (home / "labels/labels.py").write_text((here / "labels.py").read_text())
(home / "README.txt").write_text(f"""The cloud of Lantern

This machine is labels-1. Lantern rents it in Nube. Its address is {server}

  ~/labels/labels.py    runs every morning at 06:00 and prints the labels of the new orders.
                        On the first day of each month, it also writes a summary.
                        If somebody touches its permissions, run it: it has to go on working.

  The website           its pages are in the folder public/ of the bucket {site}
                        Anybody has to be able to read them. The browser asks for each file by its name.
                        The role web-editor writes the drafts, and publishes them.

You have the role technician.
""")
readable = sum(nube.decide(state, nube.identity(state, "user", "omar"), "s3:GetObject", s3("lantern-office", f), {})[0] == "allowed" for f in files)
for k, v in dict(folder=folder, star=other, count=readable, open=leak, stranger=stranger).items(): print(f"{k}={v}")
