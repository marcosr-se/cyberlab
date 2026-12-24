# Invents the directory of Lantern: people, groups, computers, rules and rights. Nothing in it is real.
import csv, os, random, shutil, sys
D = sys.argv[1]; S = os.path.join(D, ".directory"); os.makedirs(S)
R = random.SystemRandom(); ROOT = "DC=lantern,DC=example"
OFFICE = f"OU=Office,{ROOT}"; OU = {"IT": f"OU=IT,{ROOT}", "Reception": f"OU=Reception,{OFFICE}", "Accounting": f"OU=Accounting,{OFFICE}", "Warehouse": f"OU=Warehouse,{ROOT}"}
SID = f"S-1-5-21-{R.randint(10**9, 2 * 10**9)}-{R.randint(10**8, 9 * 10**8)}-{R.randint(10**9, 2 * 10**9)}"
rid = iter(range(1103, 9999))
def write(folder, name, head, rows):
    with open(os.path.join(folder, name), "w", newline="") as f:
        w = csv.writer(f, quoting=csv.QUOTE_ALL, lineterminator="\n"); w.writerow(head.split()); w.writerows(rows)

# ---- people ----
pool = ["Mia Ruiz", "Leo Prado", "Sara Campos", "Tom Haro", "Nina Rey", "Omar Haddad", "Hugo Lara", "Marta Gil", "Pablo Nieto", "Lucia Blanco", "Ivan Molina", "Rita Serra", "Dario Costa", "Olga Pons"]
R.shuffle(pool)
team = {p: ["Reception", "Accounting", "Warehouse"][i % 3] for i, p in enumerate(pool)}
login = lambda full: full.split()[0].lower()
hidden, *rest = pool
gone_open, gone_closed, here = rest[:2], rest[2:4], rest[4:]
last = lambda: f"2026-12-{R.randint(14, 23)} {R.randint(7, 19):02d}:{R.randint(0, 59):02d}"
users = [("Administrator", "Administrator", f"{SID}-500", f"CN=Users,{ROOT}", True, "2026-11-30 10:12", "The first account of the domain"),
         ("Guest", "Guest", f"{SID}-501", f"CN=Users,{ROOT}", False, "", "Closed since the first day"),
         ("Ada Marin", "ada", f"{SID}-{next(rid)}", OU["IT"], True, last(), "Looks after the servers"),
         ("Carla Vega", "carla", f"{SID}-{next(rid)}", OU["IT"], True, last(), "On duty at night"),
         ("svc-backup", "svc-backup", f"{SID}-{next(rid)}", OU["IT"], True, last(), "The program that makes the copies"),
         ("Vera Soto", "vera", f"{SID}-{next(rid)}", OFFICE, True, last(), "Director")]
users += [(p, login(p), f"{SID}-{next(rid)}", OU[team[p]], p not in gone_closed, last() if p not in gone_open + gone_closed else f"2026-{R.randint(5, 9):02d}-{R.randint(10, 28)} 09:{R.randint(10, 59)}", team[p]) for p in sorted(pool)]

# ---- groups: one inside another, down to somebody who should not be there ----
project = R.choice(["New Printers", "Moving Week", "Summer Photos"])
helper = R.choice(["Reception Team", "Accounting Team", "Warehouse Team"])
builtin, others = f"CN=Users,{ROOT}", f"OU=IT,{ROOT}"
groups = [("Domain Admins", f"{SID}-512", builtin, "They can do everything in the domain"), ("Domain Users", f"{SID}-513", builtin, "Everybody")]
groups += [(g, f"{SID}-{next(rid)}", others, d) for g, d in [("IT Support", "They look after the computers"), (project, "Only for the week of the project, in 2024"),
           ("Reception Team", "The people at the door"), ("Accounting Team", "Invoices and salaries"), ("Warehouse Team", "Boxes and vans"), ("Office Folder", "They can open the folder of the office")]]
members = [("Domain Admins", "Administrator", "user"), ("Domain Admins", "ada", "user"), ("Domain Admins", "IT Support", "group"),
           ("IT Support", "carla", "user"), ("IT Support", project, "group"), (project, login(hidden), "user"),
           ("Office Folder", "vera", "user"), ("Office Folder", "Reception Team", "group"), ("Office Folder", "Accounting Team", "group")]
members += [(f"{team[p]} Team", login(p), "user") for p in sorted(pool) if p not in gone_closed]
members += [("Domain Users", u[1], "user") for u in users if u[1] != "Guest"]

# ---- computers ----
old = R.choice(["WAREHOUSE-1", "WAREHOUSE-2", "ACCOUNTS-1", "ACCOUNTS-2", "RECEPTION-2"])
where = {"RECEPTION": OU["Reception"], "ACCOUNTS": OU["Accounting"], "WAREHOUSE": OU["Warehouse"], "SRV": OU["IT"], "DC": f"OU=Domain Controllers,{ROOT}"}
names = ["DC-1", "SRV-FILES", "SRV-COPIES", "RECEPTION-1", "RECEPTION-2", "ACCOUNTS-1", "ACCOUNTS-2", "ACCOUNTS-3", "WAREHOUSE-1", "WAREHOUSE-2"]
system = lambda n: "Windows Server 2022 Standard" if n[:3] in ("DC-", "SRV") else "Windows 7 Professional" if n == old else "Windows 11 Pro"
computers = [(n, n + "$", f"{SID}-{next(rid)}", where[n.split("-")[0]], True, last(), system(n)) for n in names]

for folder in (S, os.path.join(S, "start")):
    os.makedirs(folder, exist_ok=True)
    write(folder, "users.csv", "Name SamAccountName SID OU Enabled LastLogonDate Description", users)
    write(folder, "groups.csv", "Name SamAccountName SID OU Description", [(g, g, s, o, d) for g, s, o, d in groups])
    write(folder, "members.csv", "Group Member Kind", members)
    write(folder, "computers.csv", "Name SamAccountName SID OU Enabled LastLogonDate OperatingSystem", computers)

# ---- the papers ----
approved = ["Administrator", "ada", "carla"]
left = [(p, f"2026-{R.randint(9, 10):02d}-{R.randint(10, 30)}") for p in gone_open + gone_closed]; left.sort(key=lambda x: x[1])
for folder in (D, os.path.join(S, "start")):
    open(os.path.join(folder, "approved-admins.txt"), "w").write("\n".join(approved) + "\n")
    write(folder, "left.csv", "Name LastDay", left)
lock = R.sample([3, 5, 10, 15, 20, 30], 3); LOCK = "Minutes until the screen locks"
policies = [("Everybody", ROOT, LOCK, lock[0]), ("Everybody", ROOT, "Shortest password", 14), ("Office", OFFICE, LOCK, lock[1]), ("Office", OFFICE, "Printer", "PRINT-2"),
            ("Reception", OU["Reception"], LOCK, lock[2]), ("Warehouse", OU["Warehouse"], "USB sticks", "Forbidden"), ("IT", OU["IT"], "Remote desktop", "Allowed")]
write(D, "policies.csv", "Policy LinkedTo Setting Value", policies)
ada = f"CN=Ada Marin,{OU['IT']}"
rights = [("IT Support", "Change the password", OU["Warehouse"]), ("IT Support", "Change the password", OFFICE), (helper, "Change the policy", "Everybody"), ("Office Folder", "Read the phone number", ada),
          (R.choice([g for g in ("Reception Team", "Accounting Team", "Warehouse Team") if g != helper]), "Change the policy", "Warehouse"),
          ("Reception Team", "Change the photo", OFFICE), ("Domain Users", "Read the name", ROOT)]
R.shuffle(rights); write(D, "rights.csv", "Group Can Over", rights)

for k, v in dict(ou=team["Nina Rey"], screen=lock[0], hidden=login(hidden), helper=helper, old=old).items(): print(f"{k}={v}")
