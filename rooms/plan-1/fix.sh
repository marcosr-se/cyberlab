cd /home/student/plan
python3 - <<'P'
import csv
P = [r for r in csv.DictReader(open("people.csv")) if r["works here"] == "yes"]; used = []; out = ["role,first,second,channel"]
for role in ["lead", "technical", "communication", "legal", "management"]:
    c = [p for p in P if role in p["can do"].split()]; c.sort(key=lambda p: p["name"] == "ada" and role == "technical")
    a, b = next((a, b) for a in c for b in c if a is not b and a["name"] not in used and (a["holidays"] != b["holidays"] or a["holidays"] == "none"))
    used.append(a["name"]); out.append(f"{role},{a['name']},{b['name']},telephone")
open("contacts.csv", "w").write("\n".join(out) + "\n")
P
