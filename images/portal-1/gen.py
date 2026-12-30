"""gen.py ROOT: one hour of events, and which techniques the rules cover. Prints the answers."""
import json, os, random, sys
R = random.SystemRandom(); D = sys.argv[1]; os.makedirs(D + "/tables", exist_ok=True); T = {}
pcs = [f"lt-{p}" for p in ("ada", "leo", "nina", "tom", "mia", "omar", "sara", "ines")]
ev = [("Security", R.choice([4624] * 5 + [4625, 4688, 4688, 4688] + [5156] * 12 + [4658] * 8)) for _ in range(900)] + [("System", R.choice([7036, 7036, 1014, 6013])) for _ in range(300)]; R.shuffle(ev)
with open(D + "/events.jsonl", "w") as f: f.writelines(json.dumps({"Channel": c, "EventID": i, "Computer": R.choice(pcs)}) + "\n" for c, i in ev)
tech = {"T1566": "Phishing", "T1078": "Valid Accounts", "T1110": "Brute Force", "T1059": "Command and Scripting Interpreter", "T1053": "Scheduled Task", "T1547": "Start with the computer", "T1003": "Credential Dumping", "T1021": "Remote Services", "T1114": "Email Collection", "T1567": "Exfiltration Over Web Service", "T1486": "Data Encrypted for Impact", "T1490": "Inhibit System Recovery"}
report = R.sample(list(tech), 7); blind, off, sim = R.sample(report, 3)
rules = []
def rule(t, status, k): rules.append({"RuleName": f"{tech[t]}, rule {k}", "Technique": t, "Status": status, "Kind": R.choice(["Scheduled", "Scheduled", "NRT"])})
for t in tech:
    if t == blind: continue
    if t in (off, sim): rule(t, "Disabled" if t == off else "Template", 1)
    else:
        for k in range(R.randint(1, 3)): rule(t, "Enabled", k + 1)
R.shuffle(rules); T["Rules"] = rules; T["ThreatReport"] = [{"Technique": t, "Name": tech[t], "SeenInIncidents": R.randint(2, 40)} for t in report]
for n, rows in T.items():
    with open(f"{D}/tables/{n}.jsonl", "w") as f: f.writelines(json.dumps(r) + "\n" for r in rows)
json.dump({"now": "2027-03-10T12:00:00Z", "tables": {n: {k: "long" if isinstance(v, int) else "string" for k, v in r[0].items()} for n, r in T.items()}}, open(D + "/tables/schema.json", "w"))
print(f"blind={blind}")
