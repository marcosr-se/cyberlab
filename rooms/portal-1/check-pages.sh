python3 - <<'P'
import csv, sys
def no(t): print(t); sys.exit(1)
try: rows = {r["Number"].strip(): (r["Page"] or "").strip().lower() for r in csv.DictReader(open("/home/student/pages.csv")) if r.get("Number")}
except (OSError, KeyError): no("~/pages.csv has to keep its first line: Number,Situation,Page")
want = {"1": ("threat explorer", "it is about one email in many mailboxes."), "2": ("data loss prevention", "it is about what is inside of a message that goes out: a kind of secret number."), "3": ("insider risk management", "one message is not strange. The person is, and what they do in the last weeks."), "4": ("risky users", "it is about a login of Entra ID."), "5": ("defender for cloud", "it is about a resource of Azure, and its configuration."), "6": ("app governance", "it is about an app and its permissions, and not about a person."), "7": ("threat analytics", "somebody at Microsoft has written a report about it, and it says if it is in your house."), "8": ("workbooks", "it is a page with graphs, of Sentinel.")}
empty = [n for n in want if not rows.get(n)]
if empty: no(f"The line {empty[0]} is empty.")
wrong = [n for n, (a, why) in want.items() if rows[n] != a]
if wrong: no(f"{len(wrong)} of {len(want)} are not right. Begin with the line {wrong[0]}: {want[wrong[0]][1]}")
print("All of them are right.")
P
