python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("xdr", "/usr/local/lib/kql/xdr"); x = importlib.util.module_from_spec(importlib.util.spec_from_loader("xdr", l)); l.exec_module(x)
def no(w): print(w); sys.exit(1)
secret = json.load(open("/run/lab/secret.json"))
try: f = x.keyql(x.text("/home/student/search.txt"))
except x.Bad as e: no(f"The search does not work: {e}")
box = x.read("mailboxes"); got = {e["Id"] for e in box if f(e)}; evil = set(secret["evil"]); extra = [e for e in box if e["Id"] in got - evil]
if evil - got: no(f"{len(evil - got)} emails of the attack are not in your search.")
if extra: no(f"If you delete this, you also take a good email from people: «{extra[0]['Subject']}», of {extra[0]['From']}.")
print(f"The {len(evil)} emails of the attack, and no other.")
P
