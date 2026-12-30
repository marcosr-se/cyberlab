python3 - <<'P'
import importlib.machinery, importlib.util, json, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("xdr", "/usr/local/lib/kql/xdr"); x = importlib.util.module_from_spec(importlib.util.spec_from_loader("xdr", l)); l.exec_module(x)
def no(w): print(w); sys.exit(1)
secret = json.load(open("/run/lab/secret.json"))
import csv
try: rows = [{k: (v or "").strip() for k, v in r.items() if k} for r in csv.DictReader(l for l in open("/home/student/response.csv") if l.strip())]
except OSError: no("I cannot find ~/response.csv")
if not rows or list(rows[0]) != ["Entity", "Value", "Action"]: no("The first line must stay: Entity,Value,Action")
can = {"User": ("ResetPassword", "RevokeSessions", "DisableUser", "ConfirmCompromised"), "App": ("DisableApp",), "Device": ("Isolate",), "Email": ("SoftDelete",)}
for r in rows:
    if r["Entity"] not in can: no(f"I do not know the entity «{r['Entity']}». Here they are {', '.join(can)}.")
    if r["Action"] not in can[r["Entity"]]: no(f"For {r['Entity']}, the actions here are: {', '.join(can[r['Entity']])}.")
have = {(r["Entity"], r["Value"].lower(), r["Action"]) for r in rows}; svc = secret["svc"] + "@lantern.example"; dev = secret["device"]
for d in {v for e, v, a in have if e == "Device"} - {dev}: no(f"You isolate {d}." + (" Without the domain controller, nobody at Lantern can work." if d == "dc-1" else " It has done nothing."))
for u in {v for e, v, a in have if e == "User"} - {svc, "mia@lantern.example"}: no(f"{u} is not in this attack.")
if ("App", secret["app"].lower(), "DisableApp") not in have: no("The application still has its permission. It does not use the password of Mia, so a new password does not stop it: it goes on reading.")
if ("User", "mia@lantern.example", "RevokeSessions") not in have: no("The sessions of Mia are still open. Revoke them, besides the password.")
if ("User", svc, "DisableUser") not in have: no("The service account is still alive, and it has asked the domain for all the passwords.")
if ("Device", dev, "Isolate") not in have: no("The computer that the service account came from is still speaking with everybody.")
if ("Email", "search.txt", "SoftDelete") not in have: no("The emails are still in the mailboxes of the others, and tomorrow somebody presses. Use your search: Email,search.txt,SoftDelete")
print("The mail, the app, the two accounts and the computer: the five doors are closed.")
P
