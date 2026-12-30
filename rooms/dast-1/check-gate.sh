cd /srv/guard || exit 1
IFS=';' read -r box page < /run/lab/case
PAGE=$page python3 - <<'P' || exit 1
import os, sys, yaml
page = os.environ["PAGE"]
def no(why): print(why); sys.exit(1)
try: plan = yaml.safe_load(open("plan.yaml")); jobs = [j for j in plan["jobs"] if j.get("enabled", True)]; places = [str(u) for c in plan["env"]["contexts"] for u in c["urls"]]
except Exception as e: no(f"I cannot read plan.yaml. Look at the spaces at the beginning of the lines.\n{str(e)[:300]}")
kinds = [j.get("type") for j in jobs]
off = [r.get("id") for j in jobs for r in (j.get("policyDefinition") or {}).get("rules") or [] if str(r.get("threshold")).lower() in ("off", "false") and str(r.get("id")) != "10106"]
if off or any(str((j.get("policyDefinition") or {}).get("defaultThreshold", "")).lower() in ("off", "false") for j in jobs) or "passiveScan-config" in kinds:
    no("The plan switches off more rules than the one of HTTPS. Only one false alarm needs silence, and it has its own job.")
for k in ("spider", "activeScan", "report"):
    if k not in kinds: no(f"The plan has lost its job {k}.")
places += [str((j.get("parameters") or {}).get("url", "")) for j in jobs] + [str(r.get("url")) for j in jobs if j["type"] == "requestor" for r in j.get("requests") or []]
if not any(f"localhost/{page}" in p for p in places): no(f"The guard still does not know that /{page} exists.")
filters = [f for j in jobs if j["type"] == "alertFilter" for f in j.get("alertFilters") or []]
if not filters: no("The false alarm of the calculator still arrives. The plan needs a job alertFilter.")
for f in filters:
    if str(f.get("ruleId")) != "10202": no(f"The plan also silences the rule {f.get('ruleId')}. That one was not a false alarm.")
    if "calculator" not in str(f.get("url", "")): no("The rule 10202 is silent everywhere now. If somebody forgets the token on another page, nobody will know. Give the filter a url.")
if kinds.index("alertFilter") > kinds.index("spider"): no("The filter comes too late: the jobs go in order, and the spider already raises alerts. Put it first.")
level = [str((j.get("parameters") or {}).get("errorLevel", "")).lower() for j in jobs if j["type"] == "exitStatus"]
if not level: no("The guard sees everything and stops nobody. The plan needs a job exitStatus.")
if level[-1] != "medium": no("The exitStatus has to stop at Medium: errorLevel: Medium")
if kinds.index("exitStatus") < kinds.index("activeScan"): no("The exitStatus decides before the scan. Put it at the end.")
P
[ -f report.json ] || { echo "There is no report. Start the guard with your plan: guard plan.yaml"; exit 1; }
[ report.json -nt plan.yaml ] && [ report.json -nt /srv/site/App.java ] || { echo "The report is older than your last change. Start the guard again."; exit 1; }
left=$(alerts report.json | grep -E '^(High|Medium)'); [ -z "$left" ] || { echo "The guard still stops the website:"; echo "$left"; exit 1; }
echo "The guard knows all the pages, it is silent about one thing only, and today it lets the website go out."
