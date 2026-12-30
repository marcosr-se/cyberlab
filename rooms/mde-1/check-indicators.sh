python3 - <<'P'
import csv, sys
def no(w): print(w); sys.exit(1)
bad = dict(l.strip().split("=", 1) for l in open("/run/lab/bad"))
try: rows = [{k: (v or "").strip() for k, v in r.items() if k} for r in csv.DictReader(l for l in open("/home/student/indicators.csv") if l.strip())]
except OSError: no("I cannot find ~/indicators.csv")
if not rows or list(rows[0])[:4] != ["IndicatorType", "IndicatorValue", "Action", "Title"]: no("The first line must stay: IndicatorType,IndicatorValue,Action,Title")
kinds = {"FileSha256": ("Allow", "Audit", "Warn", "Block", "BlockAndRemediate"), "IpAddress": ("Allow", "Audit", "Warn", "Block"), "Url": ("Allow", "Audit", "Warn", "Block")}
for r in rows:
    if r["IndicatorType"] not in kinds: no(f"I do not know the type «{r['IndicatorType']}». Here they are FileSha256, IpAddress and Url.")
    if r["Action"] not in kinds[r["IndicatorType"]]: no(f"{r['IndicatorType']} cannot have the action «{r['Action']}». It can have: {', '.join(kinds[r['IndicatorType']])}.")
    if not r["Title"]: no("One line has no title. In a year, nobody will know why it is there.")
have = {(r["IndicatorType"], r["IndicatorValue"].lower()): r["Action"] for r in rows}
if have.get(("FileSha256", bad["sha"])) != "BlockAndRemediate": no("The file is not there with its SHA-256 and BlockAndRemediate. With Block alone it does not start, but it stays on the disk of the others.")
if have.get(("IpAddress", bad["ip"])) != "Block": no("The address that the program spoke to is not blocked.")
if len(rows) > 3: no("There are more lines than needed.")
print("No computer of Lantern will open that file, nor speak to that address.")
P
