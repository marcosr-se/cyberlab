python3 - <<'P'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
def tool(n): l = importlib.machinery.SourceFileLoader(n, "/usr/local/lib/kql/" + n); m = importlib.util.module_from_spec(importlib.util.spec_from_loader(n, l)); l.exec_module(m); return m
def no(w): print(w); sys.exit(1)
secret = dict(x.strip().split("=", 1) for x in open("/run/lab/secret"))
k = tool("lake")
try: d = k.load("/home/student/summary.yaml"); t, n = k.summary(d)
except (k.Bad, k.kql.Oops) as e: no(f"The rule does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
if d["binSize"] != 1440: no("Nina wants one line for each day. A binSize goes in minutes.")
if "DeviceName" not in t.columns: no("The summary has no DeviceName: nobody will know who sent it.")
total = sum(r["SentBytes"] for r in k.ask("ProxyTraffic_CL", k.kql.cut(k.clock() - k.timedelta(days=30), k.timedelta(days=1)), k.clock()).rows)
if not any(isinstance(t.rows[0].get(c), int) and sum(r[c] for r in t.rows) == total for c in t.columns): no("The sum of the bytes is not there, or it is not whole. It is sum(SentBytes).")
if len(t.rows) > n / 2: no(f"Of {n} lines, your rule makes {len(t.rows)}. A summary has to be small.")
print(f"Of {n} lines it makes {len(t.rows)}, and no byte is lost.")
P
