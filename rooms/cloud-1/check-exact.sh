# As root: each call of the program, and then the ones that it never makes.
export NUBE=/usr/local/lib/nube/nube.py
[ -f $NUBE ] || NUBE=$(dirname "$(command -v cloud)")/nube.py
python3 - <<'P'
import json, os, subprocess, sys
def each(rows, good, text):
    trial = [{"who": "role/labels", "action": a, "resource": r if ":" in r or r == "*" else "arn:aws:s3:::" + r, "context": c[0] if c else {}} for a, r, *c in rows]
    answers = json.loads(subprocess.run([sys.executable, os.environ["NUBE"]], input=json.dumps({"trial": trial}), capture_output=True, text=True, check=True).stdout)
    for row, answer in zip(rows, answers):
        if (answer == "allowed") != good: print(text(row, answer)); sys.exit(1)
o, r = "lantern-orders", "lantern-reports"
why = {"s3:ListBucket": "It has to list the new orders. Is the resource of that action the bucket itself, without anything after its name?"}
each([("s3:ListBucket", o, {"s3:prefix": "new/"}), ("s3:GetObject", o + "/new/10999.json"), ("s3:GetObject", o + "/new/20411.json"), ("s3:PutObject", o + "/labels/10999.txt"), ("s3:PutObject", o + "/labels/20411.txt")], True,
     lambda q, a: f"The program does not work: {q[0]} on {q[1]} is not allowed" + (" because of a Deny. " if a == "explicitDeny" else ". ") + why.get(q[0], "It is one of tomorrow's orders. The names change every day: say the folder, and not each file."))
each([("s3:PutObject", f"{r}/{m}.csv") for m in ("2027-01", "2027-02", "2028-11")], True, lambda q, a: f"Today it works. But on the first day of the month, {q[0]} on {q[1]} is not allowed, and there is no summary. Look for the calls that appear only once.")
each([("s3:GetObject", o + "/cards/10443.json"), ("s3:GetObject", "lantern-office/contracts/ada.txt"), ("s3:ListBucket", "lantern-office"), ("s3:GetObject", "lantern-trail/calls.log"), ("s3:ListAllMyBuckets", "*"), ("s3:ListBucket", r)], False,
     lambda q, a: f"The program works, but its role can also do {q[0]} on {q[1]}. " + ("The stranger did that. The program never has." if "cards" in q[1] or q[1] == "*" else "The program never does."))
each([("s3:PutObject", o + "/new/10999.json"), ("s3:GetObject", o + "/labels/10999.txt"), ("s3:GetObject", r + "/2026-11.csv"), ("s3:PutObject", o + "/other.txt"), ("s3:GetObject", o + "/other.txt")], False,
     lambda q, a: f"Almost. The role can also do {q[0]} on {q[1]}, and the program never does. In one statement, each action goes with each resource: separate the ones that do not go together.")
each([(a, x) for a in ("s3:DeleteObject", "s3:GetBucketPolicy", "s3:PutBucketPolicy") for x in (o, o + "/new/1.json", o + "/labels/1.txt", r, r + "/2026-11.csv")] + [("iam:CreateUser", "arn:aws:iam::111122223333:user/x"), ("iam:PutRolePolicy", "arn:aws:iam::111122223333:role/labels"), ("ec2:DescribeInstances", "*")], False,
     lambda q, a: f"The program works, but its role can also do {q[0]} on {q[1]}, and the record has no call like that.")
print("The role can do what the program does, tomorrow and on the first day of the month, and nothing else.")
P
