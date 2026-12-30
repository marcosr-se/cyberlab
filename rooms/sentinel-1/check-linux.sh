python3 - <<'P'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("dcr", "/usr/local/lib/kql/dcr-try"); d = importlib.util.module_from_spec(importlib.util.spec_from_loader("dcr", l)); l.exec_module(d)
def no(w): print(w); sys.exit(1)
try: out = d.through(d.load("/home/student/linux-rule.json"))
except (d.Bad, d.kql.Oops) as e: no(f"The rule does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the rule, or it is not in its place: {e}")
import json
raw = [json.loads(l) for l in open(d.EVENTS + "/syslog.jsonl")]; cef = lambda e: "CEF:0" in e["SyslogMessage"]
text, fire = out["Syslog"], out["CommonSecurityLog"]
if len(fire) != sum(map(cef, raw)): no("The firewall or the VPN do not arrive whole at CommonSecurityLog. That part of the rule was good.")
if any(map(cef, text)): no(f"There are still lines of {next(e for e in text if cef(e))['Computer']} in Syslog, and they are also in CommonSecurityLog. You pay for them twice.")
extra = {e["Facility"] for e in text} - {"auth", "authpriv"}
if extra: no(f"This still arrives as text, and nobody asked for it: {sorted(extra)[0]}")
if len(text) != sum(e["Facility"] in ("auth", "authpriv") and not cef(e) for e in raw): no("Some lines of auth or authpriv are lost. sshd and sudo have to arrive.")
print("Each line arrives once, and in its table.")
P
