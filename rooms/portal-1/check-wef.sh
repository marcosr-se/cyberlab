python3 - <<'P'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("wef", "/usr/local/lib/kql/wef-try"); w = importlib.util.module_from_spec(importlib.util.spec_from_loader("wef", l)); l.exec_module(w)
def no(t): print(t); sys.exit(1)
try: got, log = w.through("/home/student/subscription.xml")
except w.Bad as e: no(f"The subscription does not work: {e}")
if w.X.parse("/home/student/subscription.xml").getroot().findtext(w.NS + "SubscriptionType").strip() != "SourceInitiated": no("New laptops have to begin alone. With this type, somebody has to write each one in a list.")
ids = {(e["Channel"], e["EventID"]) for e in got}; want = {("Security", i) for i in (4624, 4625, 4688)}
if want - ids: no(f"This does not arrive, and Nina needs it: {min(want - ids)[1]}, of the log Security.")
if ids - want: no(f"This arrives, and nobody asked for it: {min(ids - want)[0]} {min(ids - want)[1]}")
if log != "ForwardedEvents": no(f"They are saved in the log {log}. The agent looks in the one of the forwarded events: ForwardedEvents.")
print("Each laptop begins alone, and sends the three events that Nina needs.")
P
