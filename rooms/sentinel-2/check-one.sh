python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("st", "/usr/local/lib/kql/sentinel-try"); s = importlib.util.module_from_spec(importlib.util.spec_from_loader("st", l)); l.exec_module(s); kql = s.kql
def no(w): print(w); sys.exit(1)
def attacks():
    """The addresses that sprayed, from the data itself."""
    q = "let o = _GetWatchlist(\"offices\") | project IPAddress; SigninLogs | where ResultType == \"50126\" and IPAddress !in (o) | summarize P = dcount(UserPrincipalName) by IPAddress | where P >= 10"
    return {r["IPAddress"] for r in kql.ask(q).rows}
try:
    rule = s.load("/home/student/spray.yaml"); days = []
    for d in ("/srv/tables", "/run/lab/other/tables"):
        kql.DATA, kql.SCHEMA = d, None; want = attacks(); offices = {r["IPAddress"] for r in kql.load("watchlist_offices").rows}; days.append((want, offices, *s.analytics(rule)))
except (s.Bad, kql.Oops) as e: no(f"The rule does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the rule, or it is not in its place: {e}")
for n, (want, offices, alerts, incidents, runs) in enumerate(days):
    if any(not i["entities"] for i in incidents) or not incidents: no("The incidents have no entity, so nobody can see the address, and Sentinel does not know that two alerts speak of the same thing.")
    names = [{v for _, v in i["entities"]} for i in incidents]
    if any(len(x & want) > 1 for x in names): no("There is an incident with two attacks inside. One alert for each result keeps them apart.")
    for ip in want:
        k = sum(ip in x for x in names)
        if k == 0: no("One of the attacks has no incident with its address.")
        if k > 1: no(f"One attack makes {k} incidents. Vera would work on the same thing {k} times. Group the alerts with the same entities.")
if not any(m.get("entityType") == "IP" for m in rule["entityMappings"]): no("The address is an entity of the type IP.")
print("One attack, one incident, and with its address inside.")
P
