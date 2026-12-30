python3 - <<'P'
import csv, sys
def no(t): print(t); sys.exit(1)
try: rows = {r["Number"].strip(): (r["Action"] or "").strip().lower() for r in csv.DictReader(open("/home/student/buttons.csv")) if r.get("Number")}
except (OSError, KeyError): no("~/buttons.csv has to keep its first line: Number,Situation,Action")
want = {"1": ("dismiss risk", "tell Entra that this risk was not real."), "2": ("confirm compromised", "tell Entra that the risk is real."), "3": ("soft delete", "it has to go out of the mailboxes, and be able to come back."), "4": ("suppression rule", "in Defender for Cloud, similar alerts stop."), "5": ("email notification rule", "somebody has to know when it happens, and far from the portal."), "6": ("session policy", "they come in, and what they do inside has a limit.")}
empty = [n for n in want if not rows.get(n)]
if empty: no(f"The line {empty[0]} is empty.")
wrong = [n for n, (a, why) in want.items() if rows[n] != a]
if wrong: no(f"{len(wrong)} of {len(want)} are not right. Begin with the line {wrong[0]}: {want[wrong[0]][1]}")
print("All of them are right.")
P
