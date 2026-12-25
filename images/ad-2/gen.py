# Invents the directory of Lantern on Friday 5 February 2027, and the events of DC-1 of the day before. Nothing in it is real.
import os, random, sys
from datetime import datetime, timedelta
out = sys.argv[1]; os.makedirs(out, exist_ok=True); os.chdir(out)
R = random.SystemRandom(); REALM = "@LANTERN.EXAMPLE"
def save(name, head, rows): open(name, "w").write("\n".join([head] + [",".join(map(str, r)) for r in rows]) + "\n")

# ---- people and computers ----
people = "mia leo tom nina omar vera hugo marta pablo lucia rita olga".split(); R.shuffle(people)
pcs = [f"{z}-{i}" for z, n in (("RECEPTION", 2), ("ACCOUNTS", 4), ("WAREHOUSE", 4), ("DESIGN", 2)) for i in range(1, n + 1)]; R.shuffle(pcs)
pc = dict(zip(people, pcs)); ips = iter(R.sample(range(20, 240), 40))
machines = [("DC-1", "0", "-"), ("ADMIN-1", "0", "ada-admin and carla-admin"), ("ADMIN-2", "1", "ada-srv"), ("SRV-FILES", "1", "-"), ("SRV-COPIES", "1", "-"), ("SRV-WEB", "1", "-"), ("SYNC-1", "0", "-"), ("IT-1", "2", "ada and carla")] + sorted((c, "2", p) for p, c in pc.items())
addr = {m: f"10.20.0.{next(ips)}" for m, *_ in machines}
save("computers.csv", "Name,Address,Tier,Person", [(m, addr[m], t, p) for m, t, p in machines])

# ---- the accounts of the programs: each one with its own trouble ----
names = ["svc-orders", "svc-labels", "svc-stock", "svc-mail"]; others = names[1:]; R.shuffle(others); deleg, (nopre, rc4, plain) = "svc-orders", others
job = {"svc-orders": "the web page of the orders for the office", "svc-labels": "the printing of the labels", "svc-stock": "the count of the warehouse", "svc-mail": "the letters to the customers"}
managed = {"svc-backup": "yes", **dict(zip(names, R.sample(["yes", "yes", "no", "no"], 4)))}
trap = R.choice(["svc-invoices", "svc-payroll", "svc-bank"]); sync = "MSOL_" + "".join(R.choice("0123456789abcdef") for _ in range(12))
old = lambda: f"{R.randint(2013, 2019)}-{R.randint(1, 12):02d}-{R.randint(10, 28)}"
new = lambda: f"2026-{R.randint(8, 12):02d}-{R.randint(10, 28)}"
acc = [("Administrator", "emergency", new(), "Required", "0x18", "None"), ("ada-admin", "admin", new(), "Required", "0x18", "None"), ("ada-srv", "admin", new(), "Required", "0x18", "None"), ("carla-admin", "admin", new(), "Required", "0x18", "None")]
acc += [(p, "person", new(), "Required", "0x18", "None") for p in sorted(people + ["ada", "carla"])]
svc = [(s, "service", old(), "Not required" if s == nopre else "Required", "0x4" if s == rc4 else "0x18", "Any service" if s == deleg else "None") for s in names]
svc += [("svc-backup", "service", old(), "Required", "0x18", "None"), (trap, "trap", new(), "Required", "0x18", "None"), (sync, "service", new(), "Required", "0x18", "None"), ("gmsa-web$", "gMSA", "2027-01-22", "Required", "0x18", "None")]
save("accounts.csv", "Account,Kind,PasswordLastSet,PreAuthentication,SupportedEncryptionTypes,Delegation", acc + sorted(svc))
on = {s: ("SRV-WEB" if s == deleg else R.choice(["SRV-FILES", "SRV-WEB"])) for s in names}
save("services.csv", "Account,What,Computer,CanBeManaged,OpensForPeople", sorted([(s, job[s], on[s], managed[s], "cifs/SRV-FILES" if s == deleg else "-") for s in names] + [("svc-backup", "the copies of every night", "SRV-COPIES", "yes", "-"),
     (sync, "it takes the accounts to the cloud of Microsoft", "SYNC-1", "no", "-"), ("gmsa-web$", "the website of the shop", "SRV-WEB", "yes", "-")]))

# ---- who has power ----
save("members.csv", "Group,Member", [("Domain Admins", x) for x in ("Administrator", "ada", "ada-admin", "carla-admin", "svc-backup")] + [("Server Admins", "ada-srv"), ("IT Support", "ada"), ("IT Support", "carla"), ("Copies", "Server Admins")])
extra = R.choice(["Old Consultants", "svc-mail", "Printer Company", "Design Team"]); ALL = "Replicating Directory Changes All"
rights = [("Domain Controllers", ALL, "the domain"), ("Administrators", ALL, "the domain"), (sync, ALL, "the domain"), (extra, ALL, "the domain"), ("IT Support", "Reset Password", "OU=Office"), ("Copies", "Read", "\\\\SRV-FILES"), ("Domain Users", "Read the name", "the domain")]
R.shuffle(rights); save("rights.csv", "Account,Right,Over", rights)
risky = R.choice(["Visitors VPN", "Old Wi-Fi", "Remote Office"])
save("templates.csv", "Template,WhoCanAsk,NameInside,ProvesWho,ManagerApproval", [("Computer", "Domain Computers", "From the directory", "a computer", "no"), ("User", "Domain Users", "From the directory", "a person", "no"), (risky, "Domain Users", "Supply in the request", "a person", "no"), ("Web Server", "Server Admins", "Supply in the request", "a website", "no")])
save("logon.csv", "Group,Tier0,Tier1,Tier2", [("Domain Admins", "yes", "yes", "yes"), ("Server Admins", "no", "yes", "no"), ("IT Support", "no", "no", "yes")])
open("traps.txt", "w").write(f"Only for Ada and Carla. Do not write it in the directory.\n\n{trap}   It runs nothing. No program and no person uses it. Its password has 60 random characters.\n           If it appears in any event, somebody is looking at doors.\n")

# ---- one day of DC-1: Thursday 4 February 2027 ----
rows = []; day = datetime(2027, 2, 4); COLS = "TimeCreated Id TargetUserName ServiceName IpAddress TicketEncryptionType PreAuthType Status LogonType AuthenticationPackageName LmPackageName Workstation SubjectUserName MemberName Properties UserAccountControl".split()
def ev(t, i, **k): rows.append((t, i, {"TargetUserName": "-", **k}))
at = lambda a, b: day + timedelta(seconds=R.randint(int(a * 3600), int(b * 3600)))
v6 = lambda m: "::ffff:" + addr[m]; enc = lambda s: "0x17" if s == rc4 else "0x12"
def tgt(t, who, m, pre="2"): ev(t, 4768, TargetUserName=who, ServiceName="krbtgt", IpAddress=v6(m), TicketEncryptionType="0x12", PreAuthType=pre, Status="0x0")
def tgs(t, who, m, s): ev(t, 4769, TargetUserName=who + REALM, ServiceName=s, IpAddress=v6(m), TicketEncryptionType=enc(s), Status="0x0")
def day_of(who, m, doors, a=8, b=9):
    t = at(a, b)
    if R.random() < .35: ev(t, 4771, TargetUserName=who, ServiceName="krbtgt/LANTERN.EXAMPLE", IpAddress=v6(m), PreAuthType="2", Status="0x18"); t += timedelta(seconds=R.randint(6, 20))
    tgt(t, who, m); tgs(t + timedelta(seconds=1), who, m, "DC-1$"); ev(t + timedelta(seconds=2), 4624, TargetUserName=who, IpAddress=addr[m], LogonType="3", AuthenticationPackageName="Kerberos", LmPackageName="-")
    for d in doors:
        for _ in range(R.randint(1, 3)): tgs(at(b, 17.5), who, m, d)
odd, ntlm, victim, *rest = R.sample(people, len(people))
use = [rc4, deleg, plain]
for i, p in enumerate(people): day_of(p, pc[p], sorted({"SRV-FILES$", use[i % 3]}))
day_of("ada", "IT-1", ["SRV-FILES$", plain]); day_of("carla", "IT-1", ["SRV-FILES$"])
day_of("ada-admin", "ADMIN-1", [], 9.2, 9.4); day_of("ada-srv", "ADMIN-2", ["SRV-FILES$", "SRV-COPIES$", "SRV-WEB$"], 10, 11); day_of("carla-admin", "ADMIN-1", [], 11, 12)
for m, *_ in machines[1:]: tgt(at(7, 8), m + "$", m); tgs(at(8, 9), m + "$", m, "DC-1$")
for s in names: tgt(at(2, 6), s, on[s], "0" if s == nopre else "2"); tgt(at(14, 17), s, on[s], "0" if s == nopre else "2")
tgt(at(1, 1.2), "svc-backup", "SRV-COPIES"); tgs(at(1.3, 1.5), "svc-backup", "SRV-COPIES", "SRV-FILES$")
tgt(at(0, .5), sync, "SYNC-1")
for k in range(48): ev(day + timedelta(minutes=30 * k + 7, seconds=R.randint(0, 50)), 4662, SubjectUserName=sync, Properties="Control Access {1131f6ad-9c07-11d1-f79f-00c04fc2dcd2}")
for _ in range(R.randint(9, 16)): ev(at(8.5, 17.5), 4776, TargetUserName=ntlm, Workstation=pc[ntlm], Status="0x0")
# an administrator of the domain, on the computer of somebody in the office: a favour
walk = pc[R.choice(rest)]; adm = R.choice(["ada-admin", "carla-admin"]); t = at(12.6, 13.2); tgt(t, adm, walk); tgs(t + timedelta(seconds=2), adm, walk, "DC-1$")
# somebody new, by the book
ev(at(9.5, 10), 4728, TargetUserName="Warehouse Team", SubjectUserName="ada-admin", MemberName='"CN=Sonia Paz,OU=Warehouse,DC=lantern,DC=example"')
ev(at(10, 11), 4738, TargetUserName="sonia", SubjectUserName="ada-admin", UserAccountControl="-")
# one account that asks for every door, from the computer of somebody else
t = at(13.5, 14.4); doors = names + ["svc-backup", trap, "SRV-FILES$", "SRV-COPIES$", "SRV-WEB$", "gmsa-web$"]; R.shuffle(doors); tgt(t, odd, pc[victim]); t += timedelta(seconds=40)
for d in doors: t += timedelta(seconds=R.randint(0, 2)); tgs(t, odd, pc[victim], d)
rows.sort(key=lambda r: r[0])
save("events.csv", ",".join(COLS), [[t.strftime("%Y-%m-%d %H:%M:%S"), i] + [k.get(c, "-") for c in COLS[2:]] for t, i, k in rows])
print(f"rc4={rc4}\nntlm={ntlm}\ntier={walk}\nodd={odd}\nwhere={pc[victim]}")
