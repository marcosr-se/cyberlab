python3 - <<'P'
import csv, sys
def no(t): print(t); sys.exit(1)
F = "/home/student/plan/"
try:
    people = {r["name"].strip().lower(): r for r in csv.DictReader(open(F + "people.csv"))}
    rows = [[(c or "").strip().lower() for c in r] for r in csv.reader(open(F + "contacts.csv", errors="replace")) if any(c.strip() for c in r)]
except OSError: no("I cannot find contacts.csv or people.csv in ~/plan.")
if rows and rows[0][0] == "role": rows = rows[1:]
if any(len(r) != 4 for r in rows): no("Every line of contacts.csv has four pieces with a comma between them: role,first,second,channel")
want = ["lead", "technical", "communication", "legal", "management"]
if sorted(r[0] for r in rows) != sorted(want): no("The list needs the same five roles, once each: " + ", ".join(want))
for role, a, b, channel in rows:
    if not a or not b: no(f"{role}: it needs two people. If the first one does not answer, who does?")
    if a == b: no(f"{role}: the second person is the same as the first one.")
    for n in (a, b):
        if n not in people: no(f"{role}: I do not find {n} in people.csv.")
        if people[n]["works here"] != "yes": no(f"{role}: {n} does not work here any more.")
        if role not in people[n]["can do"].split(): no(f"{role}: {n} cannot do that role. Look at the column can do.")
    if people[a]["holidays"] == people[b]["holidays"] == "week 52": no(f"{role}: both are away in week 52. Attackers like that week.")
    if people[a]["holidays"] == people[b]["holidays"] != "none": no(f"{role}: both are on holiday in {people[a]['holidays']}.")
    if channel not in ("telephone", "phone"): no(f"{role}: the channel is still {channel or 'empty'}. If somebody is reading the email, they read the plan too.")
first = [r[1] for r in rows]; twice = [n for n in first if first.count(n) > 1]
if twice: no(f"{twice[0]} is the first one of two roles. On the bad day, one person cannot do two things.")
print("Somebody answers for every role, in any week, and not by email.")
P
