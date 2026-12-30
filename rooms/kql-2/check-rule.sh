python3 - <<'P'
import json, os, re, subprocess, sys
F = "/home/student/detection.kql"
def no(why): print(why); sys.exit(1)
if not os.path.exists(F): no("I cannot find ~/detection.kql")
def ask(day, text=None):
    r = subprocess.run(["kql", "--json", text] if text else ["kql", "--json", "-f", F], env={**os.environ, "KQL_DATA": day}, capture_output=True, text=True, timeout=20)
    if r.returncode: no("Your rule does not work:\n" + r.stderr.strip()[:400])
    return json.loads(r.stdout)
got = ask("/srv/tables"); missing = [c for c in ("Timestamp", "DeviceId", "ReportId") if c not in got["columns"]]
if missing: no("Defender does not accept this rule. The answer needs the column " + " and ".join(missing) + ", with that name.")
if re.search(r"\bago\s*\(|\bnow\s*\(|datetime\s*\(", open(F).read()): no("Take the time out of the rule. Defender decides it with the frequency, and with yours it can lose what arrives late.")
real = 'DeviceProcessEvents | where InitiatingProcessFileName in~ ("winword.exe","excel.exe","powerpnt.exe","outlook.exe") and FileName in~ ("powershell.exe","cmd.exe","wscript.exe")'
ids = lambda t: {r["ReportId"] for r in t["rows"]}
for day, what in (("/srv/tables", "today"), ("/run/lab/days/bad", "on another day, with other programs of Nina's list")):
    want, have = ask(day, real), ids(ask(day)); lost = [r for r in want["rows"] if r["ReportId"] not in have]
    if lost: no(f"Your rule loses this, {what}: {lost[0]['InitiatingProcessFileName']} started {lost[0]['FileName']}." + (" Look at the capitals." if lost[0]["InitiatingProcessFileName"].isupper() else ""))
    if have - ids(want): x = next(r for r in ask(day, "DeviceProcessEvents")["rows"] if r["ReportId"] in have - ids(want)); no(f"Your rule rings with something normal, {what}: {x['InitiatingProcessFileName']} started {x['FileName']}.")
if ask("/run/lab/days/calm")["rows"]: no("On a day without attacks, your rule rings.")
print("It rings on the two bad days, it is quiet on the calm one, and Defender would accept it.")
P
