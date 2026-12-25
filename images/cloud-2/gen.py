"""Invents the permissions of Lantern and a month of calls. gen.py FOLDER"""
import json, random, sys
from datetime import datetime, timedelta
from pathlib import Path
R = random.SystemRandom(); H = Path(sys.argv[1]); US = "111122223333"; GITHUB = "token.actions.githubusercontent.com"
arn = lambda name, account=US: f"arn:aws:iam::{account}:role/{name}"
def save(path, *statements):
    (H / path).parent.mkdir(parents=True, exist_ok=True); (H / path).write_text(json.dumps({"Version": "2012-10-17", "Statement": list(statements)}, indent=2) + "\n")
def rule(who, action, resource=None, condition=None, effect="Allow"):
    s = {"Effect": effect, "Principal": who, "Action": action}
    if resource: s["Resource"] = resource
    if condition: s["Condition"] = condition
    return s

# ---- the three to repair ----
queue = f"arn:aws:sqs:eu-west-1:{US}:labels"
save("policies/queue.json", rule({"AWS": arn("shop")}, "sqs:SendMessage", queue), rule("*", ["sqs:ReceiveMessage", "sqs:DeleteMessage"], queue, {"ArnLike": {"aws:PrincipalArn": arn("labels", "*")}}))
save("policies/photos.json", rule("*", "s3:GetObject", "arn:aws:s3:::lantern-photos/*", {"StringLike": {"aws:Referer": "https://lantern.example/*"}}))
save("policies/deploy.json", rule({"Federated": f"arn:aws:iam::{US}:oidc-provider/{GITHUB}"}, "sts:AssumeRoleWithWebIdentity", None, {"StringEquals": {GITHUB + ":aud": "sts.amazonaws.com"}}))
(H / "README.txt").write_text(f"""Lantern Supplies, account {US}. Who needs what:

policies/queue.json    The queue "labels": one message for each label that has to be printed, with a name and an address.
                       The role "shop" sends them. The role "labels" receives them and deletes them. Nobody else.

policies/photos.json   The bucket "lantern-photos".
                       products/   photos of the lamps. For everybody: the website, the app of the telephone, a newspaper.
                       clients/    photos that customers send of their broken things, and of their homes.
                                   Only the role "website", which shows each customer their own.

policies/deploy.json   Who can put on the role "deploy", which publishes the website. It was written in 2024.
                       Only GitHub, for the repository lantern/shop, when something arrives at its branch main.

old/                   Six queues that nobody remembers. One of them is open to the world.
calls.log              The calls of the last month.
""")

# ---- six that nobody remembers: five are closed, and one lets a stranger in ----
names = ["returns", "invoices", "catalog", "stock", "parcels", "alarms"]; R.shuffle(names)
ours, office, old = [arn("shop"), arn("labels")], "198.51.100.0/24", "444455556666"
closed = [lambda q: [rule("*", "sqs:ReceiveMessage", q, {"IpAddress": {"aws:SourceIp": office}})],
          lambda q: [rule({"AWS": f"arn:aws:iam::{US}:root"}, "sqs:*", q), rule("*", "sqs:*", q, {"Bool": {"aws:SecureTransport": "false"}}, "Deny")],
          lambda q: [rule({"AWS": "*"}, "sqs:*", q, {"StringEquals": {"aws:PrincipalAccount": US}})],
          lambda q: [rule({"AWS": arn("shop")}, ["sqs:SendMessage", "sqs:ReceiveMessage"], q)],
          lambda q: [rule("*", "sqs:ReceiveMessage", q, {"ForAnyValue:StringEquals": {"aws:PrincipalArn": ours}})],
          lambda q: [rule("*", "sqs:ReceiveMessage", q, {"ArnLike": {"aws:PrincipalArn": f"arn:aws:iam::{US}:role/*"}})]]
opened = [lambda q: [rule("*", "sqs:ReceiveMessage", q, {"StringNotEquals": {"aws:PrincipalAccount": old}})],
          lambda q: [rule("*", "sqs:ReceiveMessage", q, {"ArnNotLike": {"aws:PrincipalArn": f"arn:aws:iam::{old}:*"}})],
          lambda q: [rule("*", "sqs:ReceiveMessage", q, {"ForAllValues:StringEquals": {"aws:PrincipalArn": ours}})],
          lambda q: [rule("*", "sqs:ReceiveMessage", q, {"IpAddress": {"aws:SourceIp": [office, "0.0.0.0/0"]}})]]
for name, make in zip(names, [R.choice(opened)] + R.sample(closed, 5)): save(f"old/{name}.json", *make(f"arn:aws:sqs:eu-west-1:{US}:{name}"))

# ---- a month of calls ----
start, calls = datetime(2027, 3, 1, 6), []
def call(when, ip, who, action, what, result="ok"): calls.append((when, f"{when:%Y-%m-%dT%H:%M:%SZ}  {ip}  {who}  {action}  {what}  {result}"))
later = lambda when, a, b: when + timedelta(seconds=R.randint(a, b))
hosts = R.sample(range(2, 250), 60); host = lambda: f"192.0.2.{hosts.pop()}"
web, trust, files = "arn:aws:s3:::lantern-site/", "sts:AssumeRoleWithWebIdentity", ["index.html", "style.css", "lamps.html", "contact.html", "prices.html"]
def publish(when, repo, ip):
    n = R.randint(4000, 9999); call(when, ip, "repo:" + repo, trust, arn("deploy"))
    for f in R.sample(files, R.randint(1, 4)): when = later(when, 1, 6); call(when, ip, f"assumed-role/deploy/run-{n}", "s3:PutObject", web + f)
for day in range(30):
    if day % 7 in (5, 6): continue
    for _ in range(R.randint(1, 2)): publish(later(start + timedelta(days=day), 7200, 40000), "lantern/shop:ref:refs/heads/main", host())
    for _ in range(6): call(later(start + timedelta(days=day), 0, 50000), "198.51.100.37", "assumed-role/labels/labels-1", "sqs:ReceiveMessage", queue)
publish(later(start + timedelta(days=R.randint(2, 11)), 7200, 40000), f"lantern/shop:ref:refs/heads/{R.choice(['new-lamps', 'winter', 'prices-2028'])}", host())
owner = R.choice(["lantern-shop", "lantern-lamps", "lanterns", "lantern-web", "1antern"]); repo = owner + "/" + R.choice(["shop", "site", "test-2", "demo"])
other = R.choice(["cloud-tests/hello", "free-credits/scan", "old-lamps/web"])
call(later(start + timedelta(days=R.randint(3, 20)), 0, 80000), host(), f"repo:{other}:ref:refs/heads/main", trust, arn("backup"), "AccessDenied")
when, ip = later(start + timedelta(days=R.randint(14, 26)), 60000, 80000), host(); who = "assumed-role/deploy/run-1"
call(when, ip, f"repo:{repo}:ref:refs/heads/main", trust, arn("deploy"))
for action, what in (("sts:GetCallerIdentity", "*"), ("s3:ListAllMyBuckets", "*"), ("iam:ListUsers", "*")): when = later(when, 5, 60); call(when, ip, who, action, what, "ok" if action != "iam:ListUsers" else "AccessDenied")
private = [("lantern-orders", "2027-02.csv"), ("lantern-office", "wages.xlsx"), ("lantern-site", ""), ("lantern-reports", "february.pdf")]; private[2] = ("lantern-site", "old/" + R.choice(["customers", "addresses", "invoices", "telephones"]) + R.choice(["", "-2025", "-copy"]) + ".csv"); taken = private.pop(2)
R.shuffle(private); steps = private[:2] + [taken]; R.shuffle(steps)
for bucket, f in steps: when = later(when, 10, 200); call(when, ip, who, "s3:GetObject", f"arn:aws:s3:::{bucket}/{f}", "ok" if bucket == "lantern-site" else "AccessDenied")
(H / "calls.log").write_text("\n".join(text for _, text in sorted(calls)) + "\n")
print(f"open={names[0]}"); print(f"outsider={repo}"); print("took=" + taken[1].partition("/")[2])
