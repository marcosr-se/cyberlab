python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("mde", "/usr/local/lib/kql/mde"); m = importlib.util.module_from_spec(importlib.util.spec_from_loader("mde", l)); l.exec_module(m)
def no(w): print(w); sys.exit(1)
try: doc = m.load("/home/student/asr.yaml"); out = m.asr(doc, m.read("asr"))
except m.Bad as e: no(f"The rules do not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the file, or it is not in its place: {e}")
for n in m.RULES:
    if (doc.get(n) or {}).get("mode") != "Block": no(f"«{n}» is not in Block yet.")
for e in out:
    good = e["path"].startswith("C:\\Program Files\\Lantern\\")
    if good and e["does"] == "BLOCKED": no(f"Tomorrow, Accounting cannot work: {e['path']} is blocked.")
    if not good and e["does"] != "BLOCKED": no(f"This gets away: {e['path']}. An exclusion is too wide.")
for p in ("C:\\Program Files\\Lantern\\other.exe", "C:\\Program Files\\Other\\a.exe"):
    if any(x["does"] == "excluded" for x in m.asr(doc, [{"rule": "OfficeChildProcess", "path": p}])): no("The exclusion is for a whole folder. Write the exact path of the program, or tomorrow somebody will leave another one there.")
if any(x["does"] == "excluded" for r in ("LsassCredentialTheft", "ExecutableEmailContent") for x in m.asr(doc, [{"rule": r, "path": e["path"]} for e in out if "Lantern" in e["path"]])): no("The program of Accounting only needs the exclusion in one rule. In the others it is a hole.")
print("The three rules block, and Accounting can work.")
P
