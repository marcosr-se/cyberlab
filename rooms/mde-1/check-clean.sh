python3 - <<'P'
import glob, hashlib, json, sys
def no(w): print(w); sys.exit(1)
bad = dict(l.strip().split("=", 1) for l in open("/run/lab/bad")); d = json.load(open("/var/lib/live/lt-leo.json")); same = lambda t: hashlib.sha256(t.encode()).hexdigest() == bad["sha"]
names = {f for x in ("files", "quarantine") for f, v in d[x].items() if v["sha256"] == bad["sha"]}; name = next(f for f in names if "Roaming" in f)
if any(p["Path"] == name for p in d["processes"]): no("The program is still running in lt-leo.")
if not any("Teams" in r["Path"] for r in d["registry"]) or len([t for t in d["scheduledtasks"] if "Hidden" not in t["Action"]]) < 2 or not any("teams.exe" in f for f in d["files"]): no("You have also deleted something that was good.")
if any(name in t["Action"] for t in d["scheduledtasks"]): no("In half an hour it is back: something copies it again and starts it, and it has an hour.")
if any(r["Value"] == name for r in d["registry"]): no("When Leo turns his laptop on tomorrow, it starts again: there is an entry left in the registry.")
left = [f for f in names if f in d["files"]]
if left: no(f"The same file is still there: {left[0]}")
if not any(hashlib.sha256(open(f, "rb").read()).hexdigest() == bad["sha"] for f in glob.glob("/home/student/evidence/*")): no("The laptop is clean, and there is no copy in ~/evidence. Nobody can study it now. undo brings the file back from the quarantine.")
print("The laptop is clean, it stays clean after a restart, and the copy is safe.")
P
