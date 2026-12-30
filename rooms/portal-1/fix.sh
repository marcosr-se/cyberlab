cd /home/student
python3 - <<'P'
import csv
s = open("subscription.xml").read()
for a, b in (("CollectorInitiated", "SourceInitiated"), ('<Select Path="System">*</Select>', '<Select Path="Security">*[System[(EventID=4624 or EventID=4625 or EventID=4688)]]</Select>'), ("<LogFile>Application", "<LogFile>ForwardedEvents")): s = s.replace(a, b)
open("subscription.xml", "w").write(s)
for f, v in (("pages", ["Threat Explorer", "Data loss prevention", "Insider risk management", "Risky users", "Defender for Cloud", "App governance", "Threat analytics", "Workbooks"]), ("buttons", ["Dismiss risk", "Confirm compromised", "Soft delete", "Suppression rule", "Email notification rule", "Session policy"])):
    r = list(csv.reader(open(f + ".csv")))
    with open(f + ".csv", "w", newline="") as o: csv.writer(o).writerows([r[0]] + [x[:2] + [y] for x, y in zip(r[1:], v)])
P
wef-try subscription.xml
