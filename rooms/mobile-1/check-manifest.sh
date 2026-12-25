# The two files are read as the telephone would read them
python3 - <<'P'
import sys, xml.etree.ElementTree as X
A = "{http://schemas.android.com/apk/res/android}"; R = "/home/student/phone/app/resources/"
def no(why): print(why); sys.exit(1)
def read(name):
    try: return X.parse(R + name).getroot()
    except FileNotFoundError: no(f"{name} is missing. Press Reset.")
    except X.ParseError as e: no(f"{name} is not well written XML. Look near line {e.position[0]}: a sign that does not close, or a quote.")
m = read("AndroidManifest.xml"); app = m.find("application")
if m.tag != "manifest" or app is None: no("The manifest has lost its application. Press Reset.")
get = lambda e, n: (e.get(A + n) or "").strip().lower()
perms = [p.get(A + "name", "") for p in m.iter() if p.tag.startswith("uses-permission")]
for p, why in (("INTERNET", "the app cannot speak with the server"), ("CAMERA", "nobody can add a lamp"), ("POST_NOTIFICATIONS", "nobody hears that a lamp has been on all night")):
    if "android.permission." + p not in perms: no(f"Without {p}, {why}. The app has to go on working.")
more = [p.split(".")[-1] for p in perms if p.split(".")[-1] not in ("INTERNET", "CAMERA", "POST_NOTIFICATIONS")]
if more: no(f"The app still asks for {more[0]}, and nothing in it needs that.")
S = {a.get(A + "name", "").split(".")[-1]: a for a in app.findall("activity")}
for n in ("MainActivity", "LampActivity", "HelpActivity", "ResetActivity", "GuestActivity", "HolidayActivity"):
    if n not in S: no(f"{n} is not in the manifest any more, so that screen does not open. It has to stay.")
for n, what in (("MainActivity", "android.intent.action.MAIN"), ("LampActivity", "android.intent.action.VIEW")):
    if get(S[n], "exported") != "true" or what not in [x.get(A + "name") for x in S[n].iter("action")]: no(f"{n} has to open from outside, with its filter: " + ("it is the icon of the app." if n[0] == "M" else "it is the link of a lamp."))
for n, a in S.items():
    if n in ("MainActivity", "LampActivity"): continue
    if get(a, "exported") == "true" or a.find("intent-filter") is not None: no("There is still a screen that any other app can open, and it does not ask who is there.")
if get(app, "debuggable") == "true": no("Anybody with a cable can still look inside the app while it runs: debuggable.")
if get(app, "allowBackup") != "false": no("The data of the app still goes out in the copies: allowBackup has to say false. If it is not written, it counts as true.")
if get(app, "usesCleartextTraffic") == "true": no("The manifest still says that the app may speak without encryption.")
if app.get(A + "networkSecurityConfig") != "@xml/network_security_config": no("The manifest does not point to the network configuration any more. Leave that line as it was.")
n = read("res/xml/network_security_config.xml")
if n.tag != "network-security-config": no("The network configuration has lost its first tag. Press Reset.")
clear = lambda e: (e.get("cleartextTrafficPermitted") or "").strip().lower()
for e in n.iter():
    if clear(e) == "true": no("The network configuration still lets something travel without encryption: " + ("in base-config, so with everybody." if e.tag == "base-config" else "with the server of the tests."))
for top in n:
    if top.tag == "debug-overrides": continue
    if any((c.get("src") or "").strip() == "user" for c in top.iter("certificates")): no("The app still trusts the certificates that somebody adds to the telephone: src=\"user\".")
    for t in top.iter("trust-anchors"):
        if "system" not in [(c.get("src") or "").strip() for c in t.iter("certificates")]: no("Nobody is trusted now, not even the authorities of the telephone. The app cannot speak with the shop: leave src=\"system\".")
print("It asks for what it needs, opens two doors and no more, and always speaks with encryption.")
P
