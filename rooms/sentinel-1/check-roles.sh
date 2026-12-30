python3 - <<'P'
import csv, sys
def no(w): print(w); sys.exit(1)
try: rows = [{k: (v or "").strip() for k, v in r.items() if k} for r in csv.DictReader(l for l in open("/home/student/roles.csv") if l.strip())]
except OSError: no("I cannot find ~/roles.csv")
if not rows or set(rows[0]) != {"person", "role", "scope"}: no("The first line of roles.csv must stay: person,role,scope")
short = lambda r: r.lower().replace("microsoft sentinel ", "").strip(); have = {}
for r in rows:
    if r["scope"].lower() != "rg-soc": no(f"{r['person']} has a role in «{r['scope']}». Everything of Sentinel is in rg-soc, and a role of the subscription opens the whole house.")
    have.setdefault(r["person"].lower(), set()).add(short(r["role"]))
want = {"nina": ({"contributor"}, "writes rules and installs solutions"), "vera": ({"responder", "playbook operator"}, "changes incidents, and starts playbooks by hand: they are two roles, in two lines"), "tom": ({"reader"}, "only looks"), "mia": ({"logic app contributor"}, "builds playbooks, and a playbook is a Logic App")}
real = {"reader", "responder", "contributor", "playbook operator", "automation contributor", "logic app contributor", "workbook contributor", "owner"}
for r in rows:
    if short(r["role"]) not in real: no(f"I do not know the role «{r['role']}».")
    if r["role"].lower() == "contributor": no("«Contributor» alone is a role of Azure that can change everything in the group. The one of Sentinel is written with its whole name: Microsoft Sentinel Contributor.")
for p, (w, why) in want.items():
    h = have.get(p, set())
    if w - h: no(f"{p.capitalize()} cannot work yet. Read NOTES.txt again: {p.capitalize()} {why}.")
    if h - w: no(f"{p.capitalize()} has more than needed: {', '.join(sorted(h - w))}.")
if set(have) - set(want): no("There is somebody in the file who is not in NOTES.txt.")
print("Each person can do their work, and nothing more.")
P
