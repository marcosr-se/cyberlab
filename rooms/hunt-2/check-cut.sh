python3 - <<'P'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
def tool(n): l = importlib.machinery.SourceFileLoader(n, "/usr/local/lib/kql/" + n); m = importlib.util.module_from_spec(importlib.util.spec_from_loader(n, l)); l.exec_module(m); return m
def no(w): print(w); sys.exit(1)
secret = dict(x.strip().split("=", 1) for x in open("/run/lab/secret"))
import json, os
b = tool("blast"); g = json.load(open(b.G))
if not os.path.exists("/home/student/cut.txt"): no("I cannot find ~/cut.txt")
try: a, z = b.cut("/home/student/cut.txt")
except SystemExit: no("~/cut.txt needs one line with one step, like this: A -> B")
if (a, z) not in {(x.lower(), y.lower()) for x, _, y in g["edges"]}: no(f"There is no step {a} -> {z} in the graph. Copy the two names.")
if a in ("hugo-adm", "domain admins"): no("That step is needed for the work: Hugo has to be able to manage the servers.")
left = b.paths(g, "lt-leo", (a, z))
if left: no("There is still a way: " + " -> ".join(n for _, n in left[0]))
print("From Leo's laptop, nothing critical can be reached any more, and Hugo can work.")
P
