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
    day = "on two other days" if n else "in these two days"; seen = {v for a in alerts for r in a["rows"] for v in r.values() if isinstance(v, str)}
    if want - seen: no(f"Your rule loses an attack {day}: {len(want - seen)} of {len(want)}. The ten people did not come in one hour." if rule["queryPeriod"] in ("1h", "60m") else f"Your rule loses an attack {day}: {len(want - seen)} of {len(want)}.")
    if seen & offices: no(f"Your rule rings with one of our offices, {day}. They are in the watchlist, and the next office will be there too.")
    extra = {r["IPAddress"] for r in kql.load("SigninLogs").rows} & seen - want
    if extra: no(f"Your rule rings with something normal, {day}: a train or a hotel. Ten people is the line.")
print("It sees all the attacks, also on two other days, and it is quiet with the offices, the train and the hotel.")
P
