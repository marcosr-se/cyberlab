import json, os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out + "/rule", exist_ok=True); os.chdir(out)
R = random.SystemRandom(); day = datetime(2027, 10, 5)
at = lambda h, m, s=None: day + timedelta(hours=h, minutes=m, seconds=R.randint(0, 59) if s is None else s)
iso = lambda t: t.strftime("%Y-%m-%dT%H:%M:%SZ")
def save(name, lines): open(name, "w").write("\n".join(lines) + "\n")
nums = R.sample(range(2, 250), 40); ip = lambda net: f"{net}.{nums.pop()}"

names = R.sample("tom nina mia vera omar hugo sara iker lena paul rita bruno".split(), 12)
P, W, R1, helped, *rest = names                        # who pays, who has the VPN, who installs things, who is made administrator
mails = [rest.pop() for _ in range(R.randint(1, 3))]   # others who received the same email
X, Y, Z, V = ip("203.0.113"), ip("198.51.100"), ip("192.0.2"), ip("10.13.60")
D = R.choice(["lantern-docs", "lantern-invoices", "lantern-portal", "my-lantern", "lantern-files"]) + f"{R.randint(2, 9)}.example"
S = R.choice(["autumn-glass", "vidro-catalogue", "glass-fair"]) + ".example"
far = R.choice(["Moldova", "Vietnam", "Chile", "Kazakhstan"]); age = R.randint(2, 4)
odd = R.choice(["pdf-free-setup.exe", "fonts-pack-setup.exe", "video-cutter-setup.exe"]); H = "%064x" % R.getrandbits(256)
new = f"/opt/{R.choice(['copies', 'backup', 'safe'])}/v{R.randint(2, 6)}/{R.choice(['nightly', 'copy-all', 'pack'])}.sh"; old = new.split("/v")[0] + "/" + new.split("/")[-1]
folder = R.choice(["customers", "invoices", "orders"]); box = f"/tmp/.{R.choice(['cache', 'font', 'sess'])}-{R.randint(10, 99)}.tgz"

A = []
def alert(t, rule, sev, computer, user, address, detail): A.append([t, rule, sev, computer, user, address, detail]); return A[-1]
# The copies: the exception of the rule has the old place of the program
servers = ["files", "panel", "shop-db", "mail-1"]; runs = [(at(h, 10), s) for h in (0, 2, 4, 6, 8) for s in servers]
for t, s in runs: alert(t, "Many files packed", "low", s, "svc-copies", "-", f"tar started by {new}")
# The case
m = R.randint(38, 46); alert(at(7, m), "Email with a link to a new domain", "low", "mail-1", P, "-", f"link to {D}")
for i, u in enumerate(mails): alert(at(7, m + 1 + i), "Email with a link to a new domain", "low", "mail-1", u, "-", f"link to {D}")
c_login = alert(at(8, R.randint(1, 5)), "Login from two countries in one hour", "high", "mail-1", P, X, f"Portugal 07:31 and {far} 08:0x".replace("08:0x", "08:0" + str(R.randint(1, 5))))
c_login[6] = f"Portugal 07:31 and {far} {c_login[0]:%H:%M}"
alert(at(8, R.randint(11, 14)), "New rule in a mailbox", "low", "mail-1", P, X, "emails with the word invoice go to the folder RSS")
alert(at(8, R.randint(20, 25)), "VPN from a new address", "medium", "vpn", P, X, f"gets the inside address {V}")
alert(at(8, R.randint(30, 34)), "Service account used by a person", "medium", "panel", "svc-copies", V, "opens a session with a password")
c_tar = alert(at(8, R.randint(39, 48)), "Many files packed", "low", "panel", "svc-copies", V, "tar started by /bin/bash")
# The other loud ones
alert(at(3, R.randint(5, 50)), "Malware found and deleted", "critical", "pc-test", "leo", "-", "the antivirus deleted it: test-file.com")
alert(at(5, R.randint(5, 50)), "Many failed logins", "high", "shop", "old-shop", ip("203.0.113"), f"{R.randint(180, 400)} failures and no success")
f_vpn = alert(at(7, R.randint(12, 30)), "Login from two countries in one hour", "high", "mail-1", W, Z, "Portugal 07:02 and Germany 07:10")
f_vpn[6] = f"Portugal 07:02 and Germany {f_vpn[0]:%H:%M}"
# The ones to close
b_admin = alert(at(7, R.randint(31, 55)), "New administrator", "medium", "files", "ada", "-", f"{helped} is now in the group of administrators")
eater = rest.pop(); f_bad = alert(at(8, R.randint(50, 58)), "Connection to an address of the bad list", "medium", f"pc-{eater}", eater, Y, "visits canteen-porto.example")
t_odd = alert(at(8, R.randint(15, 58)), "Program never seen before", "medium", f"pc-{R1}", R1, "-", f"{odd} {H}")
for u in (rest[0], rest[1]): alert(at(7, R.randint(5, 58)), "Email with a link to a new domain", "low", "mail-1", u, "-", f"link to {S}")
for i in range(40 - len(A)):
    u = rest[2 + i % (len(rest) - 2)]
    alert(at(R.choice([7, 8]), R.randint(3, 57)), *R.choice([("USB stick connected", "low", f"pc-{u}", u, "-", "a stick with 16 GB"), ("Three wrong passwords", "low", f"pc-{u}", u, "-", "and then the right one")]))
assert len(A) == 40
A.sort(key=lambda a: a[0]); n0 = 10 * R.randint(20, 90); ident = {id(a): f"A-{n0 + i}" for i, a in enumerate(A, 1)}
of = lambda a: ident[id(a)]
save("alerts.csv", ["id,time,rule,severity,computer,user,address,detail"] + [",".join([of(a), iso(a[0])] + a[1:]) for a in A])

save("assets.csv", ["name,importance,what for", "shop-db,3,the database of the orders", "panel,3,the panel of the office: customers and invoices", "mail-1,3,the mail of everybody", "vpn,3,the way in for who works from home",
 "shop,2,the website of the shop", "files,2,the shared folders", "pc-test,1,an old laptop to try things: alone on its own network", "pc-*,1,the computers of the people"])
jobs = {P: "accounts: pays the suppliers", W: "sales: works from home this week", R1: "design", helped: "warehouse"}
save("people.csv", ["user,work,today"] + sorted([f"{u},{jobs.get(u, R.choice(['sales', 'warehouse', 'design', 'customer service']))},{'at home' if u == W else 'at the desk in Porto since 07:30'}" for u in names] + ["ada,looks after the machines,at the desk in Porto since 07:00", "leo,programmer,arrives at 10:00"])
 + ["svc-copies,not a person: the account of the program that makes the copies,-", "old-shop,not a person: the account of the old shop. Closed in March,-"])
born = day - timedelta(days=age); camp = day - timedelta(days=R.randint(38, 55)); d = lambda t: t.strftime("%Y-%m-%d")
save("whois.csv", ["value,registered,owner"] + R.sample([f"{D},{d(born)},hidden by the owner", f"{S},{d(camp)},Vidro Norte: they sell us the glass", "canteen-porto.example,2016-03-11,Canteen of the industrial park", f"{X},-,Quick Servers: rents machines by the hour", f"{Y},-,Nimbus Hosting: 3400 websites on this same address", f"{Z},-,Lantern: the exit of our own VPN in Germany"], 6))
save("reputation.csv", ["value,bad for,says,last change"] + R.sample([f"{D},0 of 90,nothing known,-", f"{S},0 of 90,nothing known,-", f"{X},0 of 90,nothing known,-", f"{Y},14 of 90,sent false emails,2027-02-1{R.randint(0, 9)}", f"{H},31 of 70,installs advertising,{d(day - timedelta(days=9))}", "canteen-porto.example,0 of 90,nothing known,-"], 6))
save("seen.csv", ["value,computers,first time"] + R.sample([f"{D},{1 + len(mails)},{d(day)}", f"{S},{R.randint(19, 30)},{d(camp + timedelta(days=2))}", f"{X},1,{d(day)}", f"{Y},{R.randint(22, 34)},2025-01-20", f"{H},1,{d(day)}", "canteen-porto.example,27,2025-01-20"], 6))
save("changes.csv", ["date,who,what"] + [f"2027-10-03,leo,the program of the copies moves from {old} to {new}", f"2027-10-05,ada,{helped} is administrator of files until Friday: the count of the warehouse", "2027-10-07,ada,new disks for shop-db"])

# The notes of the colleague of the night: one sentence is not in the records
guess = R.choice([f"The {folder} of the panel are already outside the company.", f"{P} opened the email without looking at who sent it."])
true = [f"At {c_login[0]:%H:%M} the account of {P} logged in to the mail from {X}.", f"The domain {D} was registered on {d(born)}.", f"{1 + len(mails)} people received an email with a link to {D}.", f"At {c_tar[0]:%H:%M} the account svc-copies packed files on panel, and it was not the program of the copies."]
five = R.sample(true + [guess], 5); save("notes.txt", ["Notes of the case, first version. What is a fact, and what is not?", ""] + [f"{l}. {s}" for l, s in zip("ABCDE", five)])
four = R.sample([(t_odd, "T"), (b_admin, "B"), (f_bad, "F"), (f_vpn, "F")], 4)
save("to-close.txt", [f"{i}. {of(a)}  {a[1]}" for i, (a, _) in enumerate(four, 1)])
packed = sum(a[1] == "Many files packed" for a in A)
save("assistant.txt", ["Summary of the queue, written by the assistant:", "", f"- {packed} alerts of the rule Many files packed. Same rule, same account, same severity:",
 f"  they are the program of the copies. I propose to close the {packed} together, as benign.", f"- 2 emails with a link to {S}. It is a supplier. I propose to close them, as benign.", "- 1 malware on pc-test, already deleted. I propose to close it."])

# The same thing as records, to repair the rule: today until nine, and the whole Monday
def rec(i, t, host, user, parent, program, command): return dict(id=i, time=iso(t), host=host, user=user, parent=parent, program=program, command=command)
def life(base, hours):
    L = [(base + timedelta(minutes=10, hours=h, seconds=R.randint(0, 50)), s, "svc-copies", new, "/usr/bin/tar", f"tar -czf /srv/safe/{s}-{h:02d}.tgz /srv/{s}") for h in range(0, hours, 2) for s in servers]
    for _ in range(hours * 25):
        t = base + timedelta(seconds=R.randint(0, hours * 3600 - 1)); s = R.choice(servers + ["shop"])
        L.append((t, s) + R.choice([("leo", "/bin/bash", "/usr/bin/ls", "ls -la"), ("root", "/usr/sbin/cron", "/bin/sh", "sh -c /usr/local/bin/clean"), ("ada", "/bin/bash", "/usr/bin/tar", f"tar tzf /srv/safe/{s}-00.tgz"), ("www", "/usr/bin/java", "/usr/bin/convert", "convert lamp.png lamp.jpg"), ("ada", "/bin/bash", "/usr/bin/df", "df -h")]))
    return L
today = life(day, 9) + [(c_tar[0], "panel", "svc-copies", "/bin/bash", "/usr/bin/tar", f"tar -czf {box} /srv/panel/{folder}")]
for name, L in (("attack", today), ("normal", life(day - timedelta(days=1), 24))): save(f"rule/{name}-process.jsonl", [json.dumps(rec(i, *x)) for i, x in enumerate(sorted(L), 1)])
save("rule/packed.yml", f"""title: Many files packed
description: Whoever wants to take data out packs it first. The program of the copies does it too.
logsource:
  category: process
detection:
  selection:
    program|endswith: '/tar'
    command|contains: ' -czf '
  filter:
    parent: '{old}'
  condition: selection and not filter
level: low""".split("\n"))
print(f"first={of(c_login)}\ncase={6 + len(mails)}\nage={age}\nfacts={'ABCDE'[five.index(guess)]}\nclose={''.join(k for _, k in four)}\nhidden={of(c_tar)}")
