# As root: what would Nube answer to nobody, to the web team and to a user without permission?
export NUBE=/usr/local/lib/nube/nube.py STATE=/var/lib/nube/state.json
[ -f $NUBE ] || { NUBE=$(dirname "$(command -v cloud)")/nube.py; STATE=$HOME/.nube/state.json; }
python3 - <<'P'
import json, os, subprocess, sys
state = json.load(open(os.environ["STATE"]))
site = next(b for b, d in state["buckets"].items() if "public/index.html" in d["objects"] or "old/labels-settings.ini" in d["objects"])
arn, files = "arn:aws:s3:::" + site, state["buckets"][site]["objects"]
def stop(text): print(text); sys.exit(1)
def ask(rows):
    trial = [{"who": w, "action": "s3:" + a, "resource": arn + ("/" + k if k else ""), "context": c[0] if c else {}} for w, a, k, *c in rows]
    return json.loads(subprocess.run([sys.executable, os.environ["NUBE"]], input=json.dumps({"trial": trial}), capture_output=True, text=True, check=True).stdout)
def each(rows, good, text):
    for row, answer in zip(rows, ask(rows)):
        if (answer == "allowed") != good: stop(text(row, answer))
# what worked has to go on working
pages = ["public/index.html", "public/style.css", "public/img/lamp.svg", "public/2027/new-lamp.jpg"]
if "public/index.html" not in files: stop(f"public/index.html is not in {site} any more, and it is the first page of the website.")
each([(None, "GetObject", p) for p in pages], True, lambda r, a: f"The website is broken: a visitor asks for {r[2]}, and the answer is no" + (", because of a Deny. A Deny wins over any Allow." if a == "explicitDeny" else "."))
team = "role/web-editor"
each([(team, "GetObject", "drafts/new.txt"), (team, "PutObject", "drafts/new.txt"), (team, "PutObject", "public/index.html"), (team, "DeleteObject", "drafts/new.txt"), (team, "ListBucket", "")], True,
     lambda r, a: f"The website is fine, but the web team cannot work: {r[1]} on {r[2] or 'the bucket'} is not allowed to web-editor any more. A Deny for everybody is also for them.")
# and now, what anybody can try
private = [k for k in files if not k.startswith("public/")] + ["drafts/next-draft.txt", "old/another.zip", "publicity/plan.txt", "accounts.csv"]
each([(None, "GetObject", k) for k in private], False, lambda r, a: f"The website works, but anybody can still read {r[2]}.")
each([(None, "ListBucket", "", {"s3:prefix": p}) for p in ("", "public/", "drafts/", "old/")], False, lambda r, a: "The files are closed, but anybody can still ask for the list of their names. The browser never asks for that list.")
each([(None, a, k) for a in ("PutObject", "DeleteObject") for k in ("public/index.html", "drafts/x.txt")], False, lambda r, a: f"Anybody can now do {r[1]} on {r[2]}. Visitors only read.")
each([("user/omar", "GetObject", k) for k in private], False, lambda r, a: f"Omar has nothing to do with the website, and he can read {r[2]}.")
print("Anybody can read the pages of the website, and nothing else. The web team works as before.")
P
