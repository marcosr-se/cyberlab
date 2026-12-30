python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("mde", "/usr/local/lib/kql/mde"); m = importlib.util.module_from_spec(importlib.util.spec_from_loader("mde", l)); l.exec_module(m)
def no(w): print(w); sys.exit(1)
try:
    pcs = m.read("computers") + [{"name": "srv-new", "os": "WindowsServer2025", "tag": ""}, {"name": "lt-new", "os": "Windows11", "tag": "office"}, {"name": "srv-bank", "os": "WindowsServer2022", "tag": "critical"}]; out = m.groups(m.load("/home/student/groups.yaml"), pcs)
except m.Bad as e: no(f"The groups do not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
for c in pcs:
    g = out[c["name"]]; kind = "critical" if c["tag"] == "critical" else "server" if "Server" in c["os"] else "laptop"; want = "full" if kind == "laptop" else "semi-all"; new = " (it is a new computer, that arrives tomorrow)" if c["name"] in ("srv-new", "lt-new", "srv-bank") else ""
    if g["automation"] != want: no(f"{c['name']}{new} is in the group {g['name']}, with {m.LEVELS[g['automation']]}, and NOTES.txt asks for {m.LEVELS[want]}.")
g = lambda t: {out[c["name"]]["name"] for c in pcs if t(c)}
if g(lambda c: c["tag"] == "critical") & g(lambda c: c["tag"] != "critical"): no("The critical ones need a group of their own: only Hugo works on them, and who may enter is decided by group.")
print("Each computer is in its group, also the ones that arrive tomorrow.")
P
