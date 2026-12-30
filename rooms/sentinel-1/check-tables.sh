python3 - <<'P'
import json, sys
def no(w): print(w); sys.exit(1)
try: t = json.load(open("/home/student/tables.json"))
except OSError: no("I cannot find ~/tables.json")
except ValueError as e: no(f"tables.json is not good JSON. Look near the line {e.lineno}: a comma or a quote.")
want = {"SecurityEvent": ("analytics", 90, 365), "SigninLogs": ("analytics", 90, 365), "Syslog": ("analytics", 90, 90), "DeviceProcessEvents": ("analytics", 90, 90), "ProxyTraffic_CL": ("lake", None, 730)}
for n, (tier, a, total) in want.items():
    x = t.get(n)
    if not isinstance(x, dict): no(f"{n} is not in the plan.")
    have = str(x.get("tier", "")).lower().replace("data ", "")
    if have not in ("analytics", "lake", "xdr"): no(f"The tier of {n} is analytics, lake or xdr.")
    if have == "xdr": no(f"{n} is only in the tier of Defender, and there it lives 30 days. Bring it to Sentinel." if n[:6] == "Device" else f"{n} is not a table of Defender, so it cannot be in the tier xdr.")
    if have != tier: no(f"{n} is in the lake, and a rule asks it every hour. There, the rule stops." if tier == "analytics" else f"{n} is enormous and no rule asks it. It does not need the expensive place.")
    if tier == "analytics" and x.get("analyticsDays") != a: no(f"{n}: how many days do you ask it with rules and quick questions? NOTES.txt says it. Here it says {x.get('analyticsDays')}.")
    if tier == "lake" and x.get("analyticsDays"): no(f"{n} is in the lake, so it has no analyticsDays. Take that part away.")
    if x.get("totalDays") != total: no(f"{n}: in total it has to stay {total} days, and here it says {x.get('totalDays')}.")
print("The quick place has only what you ask every day, and the law has its year.")
P
