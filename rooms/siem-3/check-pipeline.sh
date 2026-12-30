python3 - <<'P'
import json, sys, urllib.request as u
def no(why): print(why); sys.exit(1)
lines = {"a": "2027-02-23 23:14:05 gate login-failed user=kira from=198.51.100.23 port=50122", "b": "2027-07-02 08:00:09 gate login-ok user=jean-luc.m from=2001:db8::5 port=4100", "c": "2027-02-23 23:59:01 gate: disk 91% full"}
docs = [{"_index": "x", "_id": k, "_source": {"message": v, "received": "2027-02-23T22:59:02Z", "host": "gate-1"}} for k, v in lines.items()]
try: r = json.load(u.urlopen(u.Request("http://localhost:9200/_ingest/pipeline/door/_simulate", json.dumps({"docs": docs}).encode(), {"Content-Type": "application/json"})))["docs"]
except u.HTTPError as e: no("OpenSearch does not have your pipeline yet: siem PUT /_ingest/pipeline/door door-pipeline.json" if e.code in (400, 404) else str(e))
def of(i): return r[i].get("doc", {}).get("_source")
def get(d, path):
    for k in path.split("."): d = (d or {}).get(k)
    return d
a, b, c = of(0), of(1), of(2)
if not a: no("Your pipeline fails with a normal line:\n" + lines["a"] + "\n" + str(r[0].get("error", {}).get("reason"))[:300])
if a.get("tags"): no("Your pipeline does not understand a normal line, and marks it as strange:\n" + lines["a"])
for k, v in {"event.action": "login-failed", "user.name": "kira", "source.ip": "198.51.100.23"}.items():
    if get(a, k) != v: no(f"From the line\n{lines['a']}\nthe field {k} should be {v}, and it is {get(a, k)}.")
if not str(a.get("@timestamp", "")).startswith(("2027-02-23T22:14:05", "2027-02-23T23:14:05.000+01:00")): no(f"The gate wrote 23:14:05 in Vienna, in February. In UTC it is 22:14:05, and your record says {a.get('@timestamp')}.")
if not b or get(b, "user.name") != "jean-luc.m" or get(b, "source.ip") != "2001:db8::5": no("It fails with a name that has a dot and an address of IPv6:\n" + lines["b"])
if not str(b.get("@timestamp", "")).startswith(("2027-07-02T06:00:09", "2027-07-02T08:00:09.000+02:00")): no(f"In February it is right, and in July it is not. In summer Vienna has two hours more than UTC. Write the name of the place, and not a number. Your record says {b.get('@timestamp')}.")
if not c: no("A line of another kind breaks the pipeline, and the record is lost:\n" + lines["c"] + "\nIt needs on_failure.")
if "not-understood" not in str(c.get("tags")): no("A line that it does not understand has to carry the tag not-understood.")
if not str(c.get("@timestamp", "")).startswith("2027-02-23T22:59:02"): no("A line that it does not understand needs a time too. Take the one of `received`.")
print("It understands the gate in winter and in summer, and it does not lose what it does not understand.")
P
