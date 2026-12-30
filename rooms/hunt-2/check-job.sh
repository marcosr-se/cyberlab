python3 - <<'P'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
def tool(n): l = importlib.machinery.SourceFileLoader(n, "/usr/local/lib/kql/" + n); m = importlib.util.module_from_spec(importlib.util.spec_from_loader(n, l)); l.exec_module(m); return m
def no(w): print(w); sys.exit(1)
secret = dict(x.strip().split("=", 1) for x in open("/run/lab/secret"))
k = tool("lake")
try: d = k.load("/home/student/job.yaml"); t = k.job(d)
except (k.Bad, k.kql.Oops) as e: no(f"The job does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
want = k.ask(f'ProxyTraffic_CL | where RemoteIP == "{secret["live"]}"', k.clock() - k.timedelta(days=400), k.clock())
if not t.rows: no("The job finds nothing. Which address was it?")
if any(r.get("RemoteIP", secret["live"]) != secret["live"] for r in t.rows) or len(t.rows) > len(want.rows): no("The job brings lines that have nothing to do with the address. The quick place is the expensive one: bring only what you need.")
if min(r["TimeGenerated"] for r in t.rows) != min(r["TimeGenerated"] for r in want.rows): no(f"It does not reach the beginning. The lake has 400 days, and you read {d['lookbackDays']}.")
print("The job reads all the lake, and brings only the lines of that address.")
P
