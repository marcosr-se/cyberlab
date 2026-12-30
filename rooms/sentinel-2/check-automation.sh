python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("st", "/usr/local/lib/kql/sentinel-try"); s = importlib.util.module_from_spec(importlib.util.spec_from_loader("st", l)); l.exec_module(s); kql = s.kql
def no(w): print(w); sys.exit(1)
try:
    rules = s.load("/home/student/automation.yaml"); books = s.playbooks("/home/student/playbooks"); out = s.automation(rules, json.load(open("/srv/incidents.json")), books)
except (s.Bad, kql.Oops) as e: no(f"The automation does not work: {e}")
except (KeyError, TypeError, AttributeError, OSError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
for i in out:
    test = i["IPAddress"] == "198.51.100.7" and i["created"] < "2027-03-13"; what = f"«{i['IncidentTitle']}» of {i['IPAddress']}, on 2027-{i['created'][5:10]}"
    if test:
        if i["ran"]: no(f"{what}, starts the playbook, and it is the company that tests us.")
        if i["IncidentStatus"] != "Closed" or i["classification"] != "BenignPositive": no(f"{what}, is of the test, and it is not closed as BenignPositive.")
    else:
        if i["IncidentStatus"] == "Closed": no(f"{what}, is closed alone, and it is not of the test." + (" The test has finished by then." if i["IPAddress"] == "198.51.100.7" else ""))
        if i["IncidentSeverity"] == "High" and (i["owner"] != "Vera" or not i["ran"]): no(f"{what}, is of severity High, and it has to go to Vera and start the playbook.")
        if i["IncidentSeverity"] != "High" and i["ran"]: no(f"{what}, starts the playbook, and only the ones of severity High do that.")
print("The test closes alone until the 12th, and the rest arrives at Vera with the address blocked.")
P
