python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("xdr", "/usr/local/lib/kql/xdr"); x = importlib.util.module_from_spec(importlib.util.spec_from_loader("xdr", l)); l.exec_module(x)
def no(w): print(w); sys.exit(1)
secret = json.load(open("/run/lab/secret.json"))
import yaml
try: d = yaml.safe_load(x.text("/home/student/audit.yaml")); got = x.audit(d)
except yaml.YAMLError: no("The file is not good YAML. Look at the spaces.")
except x.Bad as e: no(f"The search does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
others = {r["UserId"] for r in got} - {"mia@lantern.example"}
if others or not d.get("users"): no("Your search looks at other people too, and nobody has asked that.")
if set(d.get("operations") or []) != {"MailItemsAccessed"}: no("The question is what was opened in a mailbox: one activity, MailItemsAccessed.")
if (str(d["start"]), str(d["end"])) != ("2027-03-09", "2027-03-10"): no("The dates are the 9th and the 10th of March of 2027.")
print(f"{len(got)} records, only of Mia, and only of those two days.")
P
