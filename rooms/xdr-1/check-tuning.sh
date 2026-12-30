python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("xdr", "/usr/local/lib/kql/xdr"); x = importlib.util.module_from_spec(importlib.util.spec_from_loader("xdr", l)); l.exec_module(x)
def no(w): print(w); sys.exit(1)
secret = json.load(open("/run/lab/secret.json"))
import yaml
try: doc = yaml.safe_load(x.text("/home/student/tuning.yaml")); week = x.tuning(doc, x.read("noise")); later = x.tuning(doc, secret["later"])
except yaml.YAMLError: no("The file is not good YAML. Look at the spaces and the quotes.")
except x.Bad as e: no(f"The rule does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
wrong = [a for a in week if a["Account"] != "svc-inventory"] + [a for a in later if not a["good"]]
if wrong: no(f"Your rule also catches this, and nobody would see it: {wrong[0]['Title']}, of {wrong[0]['Account']} in {wrong[0]['Device']}: {wrong[0]['CommandLine']}")
if len(week) < 9 or sum(a["good"] for a in later) < 2: no("Some alerts of the inventory still arrive at the queue. Tomorrow there will be more laptops.")
if doc["action"] != "Resolve alert": no("Nina wants to be able to count them. A hidden alert makes no incident and does not stay in the queue; a resolved one stays there, closed.")
print("The inventory does not bother any more, and everything that looks like it still rings.")
P
