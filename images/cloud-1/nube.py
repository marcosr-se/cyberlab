#!/usr/bin/python3 -I
"""Nube, a small invented cloud. It receives one request, decides, and answers. It keeps everything in one file.
The policies are the ones of AWS, for the simple case of one account:
  1. a statement with "Deny" that matches: no      2. if not, one with "Allow" that matches: yes      3. if not: no"""
import fcntl, fnmatch, hashlib, hmac, ipaddress, json, os, re, sys
from datetime import datetime, timezone
from pathlib import Path

HOME = Path("/var/lib/nube")
SYSTEM = HOME.exists()                      # without it, this is a rehearsal on another computer
STATE = (HOME if SYSTEM else Path(os.environ["HOME"]) / ".nube") / "state.json"

class No(Exception):
    def __init__(self, code, text): super().__init__(text); self.code = code

many = lambda x: x if isinstance(x, list) else [x]
def like(pattern, text):
    """* is anything, also with / and : inside. ? is one character."""
    return re.fullmatch("".join(".*" if c == "*" else "." if c == "?" else re.escape(c) for c in pattern), text, re.S) is not None

# ---- the conditions ----
def in_range(value, text):
    try: return ipaddress.ip_address(value) in ipaddress.ip_network(text, strict=False)
    except ValueError: return False
TESTS = {"StringEquals": lambda v, p: v == p, "StringLike": lambda v, p: like(p, v), "IpAddress": in_range, "Bool": lambda v, p: v.lower() == str(p).lower()}
NOT = {"StringNotEquals": "StringEquals", "StringNotLike": "StringLike", "NotIpAddress": "IpAddress"}
KEYS = ["aws:sourceip", "aws:securetransport", "s3:prefix"]

def condition(statement, context):
    """Every test has to be true. A test has several values: one of them is enough."""
    for test, keys in statement.get("Condition", {}).items():
        for key, wanted in keys.items():
            value, negative = context.get(key.lower()), test in NOT
            hit = value is not None and any(TESTS[NOT.get(test, test)](value, p) for p in many(wanted))
            if hit == negative: return False
    return True

# ---- the decision ----
def principal(statement, who):
    p = statement["Principal"]
    if p == "*": return True
    for a in many(p.get("AWS", [])):
        if a == "*": return True
        if who and a in (who["policy_arn"], who["arn"]): return True
        # The whole account: a "Deny" is for everybody in it. An "Allow" only lets the account decide with its own policies.
        if who and statement["Effect"] == "Deny" and re.fullmatch(r"(arn:aws:iam::)?\d{12}(:root)?", a): return True
    return False

def matches(statement, action, resource, context):
    a = any(like(p.lower(), action.lower()) for p in many(statement.get("Action", statement.get("NotAction"))))
    r = any(like(p, resource) for p in many(statement.get("Resource", statement.get("NotResource"))))
    return a == ("Action" in statement) and r == ("Resource" in statement) and condition(statement, context)

def decide(state, who, action, resource, context, resource_policy=True):
    """Returns allowed, explicitDeny or implicitDeny, and the statements that decided it: (kind of policy, name of the policy, statement)."""
    found = []
    if who:
        for name, doc in who["policies"].items():
            found += [("identity-based", name, s) for s in many(doc["Statement"]) if matches(s, action, resource, context)]
    bucket = state["buckets"].get(resource[13:].split("/")[0]) if resource.startswith("arn:aws:s3:::") else None
    if resource_policy and bucket and bucket["policy"]:
        found += [("resource-based", "bucket", s) for s in many(bucket["policy"]["Statement"]) if principal(s, who) and matches(s, action, resource, context)]
    deny = [f for f in found if f[2]["Effect"] == "Deny"]
    return ("explicitDeny", deny) if deny else ("allowed", found) if found else ("implicitDeny", [])

# ---- is this policy well written? ----
OBJECT = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
BUCKET = ["s3:ListBucket", "s3:GetBucketPolicy", "s3:PutBucketPolicy", "s3:DeleteBucketPolicy"]
def validate(doc, bucket=None):
    bad = lambda text: No("MalformedPolicy" if bucket else "MalformedPolicyDocument", text)
    if not isinstance(doc, dict) or "Statement" not in doc: raise bad("The policy has no Statement.")
    if doc.get("Version") not in ("2012-10-17", "2008-10-17"): raise bad('The policy must contain a valid version string: "Version": "2012-10-17".')
    extra = set(doc) - {"Version", "Id", "Statement"}
    if extra: raise bad(f"The policy has something that does not go there: {', '.join(sorted(extra))}.")
    if not many(doc["Statement"]): raise bad("The list of statements is empty.")
    for n, s in enumerate(many(doc["Statement"]), 1):
        here = f"Statement {n}: "
        if not isinstance(s, dict): raise bad(here + "it has to be between { and }.")
        extra = set(s) - {"Sid", "Effect", "Principal", "Action", "NotAction", "Resource", "NotResource", "Condition"}
        if extra: raise bad(here + f"Nube does not know the element {', '.join(sorted(extra))}. Look at the capital letters.")
        if s.get("Effect") not in ("Allow", "Deny"): raise bad(here + 'Effect is "Allow" or "Deny".')
        if ("Action" in s) == ("NotAction" in s): raise bad(here + "it needs one Action.")
        if ("Resource" in s) == ("NotResource" in s): raise bad(here + "it needs one Resource.")
        actions, resources = many(s.get("Action", s.get("NotAction"))), many(s.get("Resource", s.get("NotResource")))
        if not actions or not resources or not all(isinstance(x, str) for x in actions + resources): raise bad(here + "Action and Resource are texts, or lists of texts.")
        for a in actions:
            if a != "*" and not re.fullmatch(r"[a-z0-9-]+:[A-Za-z*?]+", a): raise bad(here + f'"{a}" is not an action. An action looks like "s3:GetObject".')
        for r in resources:
            if r != "*" and not re.fullmatch(r"arn:aws:[a-z0-9-]+:[^:]*:[^:]*:.+", r): raise bad(here + f'"{r}" is not a resource. A resource looks like "arn:aws:s3:::bucket/folder/*".')
        for test, keys in s.get("Condition", {}).items():
            if test not in TESTS and test not in NOT: raise bad(here + f"Nube does not know the condition {test}.")
            for k in keys:
                if k.lower() not in KEYS: raise bad(here + f"Nube does not know the condition key {k}.")
        if bucket is None:
            if "Principal" in s: raise bad(here + "Policy document should not specify a principal.")
            continue
        p = s.get("Principal")
        if p != "*" and not (isinstance(p, dict) and p and set(p) <= {"AWS", "Service"}): raise bad(here + 'the policy of a bucket needs a Principal: "*", or {"AWS": "arn:aws:iam::…"}.')
        arn = f"arn:aws:s3:::{bucket}"
        if any(r != arn and not r.startswith(arn + "/") for r in resources): raise bad(here + f"Policy has invalid resource. This policy can only talk about {arn} and what is in it.")
        if "Action" in s and not all(any(like(a.lower(), known.lower()) and any((r == arn) == (known in BUCKET) for r in resources) for known in OBJECT + BUCKET) for a in actions):
            raise bad(here + "Action does not apply to any resource(s) in statement. Some actions are about the bucket, and others about the files in it.")

# ---- who is asking? ----
def identity(state, kind, name, session=None):
    book = state["users" if kind == "user" else "roles"]
    if name not in book: raise No("NoSuchEntity", f"The {kind} with name {name} cannot be found.")
    arn = f"arn:aws:iam::{state['account']}:{kind}/{name}"
    return {"kind": kind, "name": name, "policies": book[name]["policies"], "policy_arn": arn,
            "arn": arn if kind == "user" else f"arn:aws:sts::{state['account']}:assumed-role/{name}/{session or 'session'}", "id": book[name]["id"] + ("" if kind == "user" else f":{session or 'session'}")}

def caller(state, r):
    if r.get("anonymous"): return None
    if r.get("machine"):
        role = state["instances"][state["here"]]["role"]
        if not role: raise No("NoCredentials", "Unable to locate credentials. There is no key, and this machine has no role.")
        return identity(state, "role", role, state["here"])
    key, session = r.get("key"), state["sessions"].get(r.get("key"))
    owner = next(((u, d["keys"][key]) for u, d in state["users"].items() if key in d["keys"]), None)
    if session: secret, ok = session["secret"], session["token"] == r.get("token")
    elif owner: secret, ok = owner[1]["secret"], owner[1]["status"] == "Active"
    else: secret, ok = "", False
    if not ok: raise No("InvalidClientTokenId", "The security token included in the request is invalid. This key does not exist, or it is inactive.")
    if not hmac.compare_digest(hmac.new(secret.encode(), r["body"].encode(), hashlib.sha256).hexdigest(), r.get("signature", "")):
        raise No("SignatureDoesNotMatch", "The request signature we calculated does not match the signature you provided. Check your key and signing method.")
    return identity(state, "role", session["role"], session["name"]) if session else identity(state, "user", owner[0])

# ---- what can be asked ----
def need(state, who, action, resource="*", **context):
    context = {"aws:sourceip": state["instances"][state["here"]]["address"], "aws:securetransport": "true", **{k.replace("_", ":"): v for k, v in context.items()}}
    answer, why = decide(state, who, action, resource, context)
    if answer == "allowed": return
    name = f"User: {who['arn']}" if who else "Nobody has logged in: this call"
    reason = f"with an explicit deny in {'an' if why[0][0] == 'identity-based' else 'a'} {why[0][0]} policy" if why else f"because no {'identity-based' if who else 'resource-based'} policy allows the {action} action"
    raise No("AccessDenied", f"{name} is not authorized to perform: {action} on resource: \"{resource}\" {reason}")

def bucket_of(state, name):
    if name not in state["buckets"]: raise No("NoSuchBucket", f"The specified bucket does not exist: {name}")
    return state["buckets"][name]

now = lambda: datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S")
def arn(b, key=""): return f"arn:aws:s3:::{b}" + (f"/{key}" if key else "")

def run(state, who, name, q):
    """Does one operation. Returns the answer, and True if something has changed."""
    if name == "GetCallerIdentity":
        if not who: raise No("MissingAuthenticationToken", "Request is missing Authentication Token")
        return {"UserId": who["id"], "Account": state["account"], "Arn": who["arn"]}, False
    if name == "ListBuckets":
        need(state, who, "s3:ListAllMyBuckets", "arn:aws:s3:::*")
        return [[b["created"], n] for n, b in sorted(state["buckets"].items())], False
    if name in ("ListObjects", "GetObject", "PutObject", "DeleteObject"):
        b, key = q["bucket"], q.get("key", "")
        found = bucket_of(state, b)
        if name == "ListObjects":
            need(state, who, "s3:ListBucket", arn(b), s3_prefix=key)
            return [[o["time"], len(o["text"].encode()), k] for k, o in sorted(found["objects"].items()) if k.startswith(key)], False
        need(state, who, "s3:" + name, arn(b, key))
        if name == "PutObject":
            found["objects"][key] = {"time": now(), "text": q["text"]}; return None, True
        if key not in found["objects"]: raise No("NoSuchKey", f"The specified key does not exist: {key}")
        if name == "GetObject": return found["objects"][key]["text"], False
        del found["objects"][key]; return None, True
    if name in ("GetBucketPolicy", "PutBucketPolicy", "DeleteBucketPolicy"):
        b = q["bucket"]; found = bucket_of(state, b); need(state, who, "s3:" + name, arn(b))
        if name == "GetBucketPolicy":
            if not found["policy"]: raise No("NoSuchBucketPolicy", "The bucket policy does not exist")
            return found["policy"], False
        if name == "PutBucketPolicy": validate(q["policy"], b)
        before, found["policy"] = found["policy"], q.get("policy")
        try: need(state, who, "s3:PutBucketPolicy", arn(b))
        except No:
            found["policy"] = before
            raise No("AccessDenied", "The new bucket policy will not allow you to update the bucket policy in the future. A Deny for everybody is also for you.")
        return None, True
    if name == "SimulatePrincipalPolicy":
        m = re.fullmatch(r"arn:aws:iam::\d{12}:(user|role)/(.+)", q["principal"])
        if not m: raise No("InvalidInput", f'Invalid Entity Arn: {q["principal"]}')
        need(state, who, "iam:SimulatePrincipalPolicy", q["principal"])
        whose, results = identity(state, *m.groups()), []
        for a in q["actions"]:
            for r in q["resources"]:
                answer, why = decide(state, whose, a, r, {}, resource_policy=False)
                results.append({"EvalActionName": a, "EvalResourceName": r, "EvalDecision": answer, "MatchedStatements": [{"SourcePolicyId": p, "Sid": s.get("Sid", "")} for _, p, s in why]})
        return {"EvaluationResults": results}, False
    me = f"arn:aws:iam::{state['account']}:"
    if name in ("ListUsers", "ListRoles"):
        need(state, who, "iam:" + name, me + "*")
        kind = "User" if name == "ListUsers" else "Role"
        return {kind + "s": [{kind + "Name": n, "Arn": f"{me}{kind.lower()}/{n}", "CreateDate": d["created"]} for n, d in sorted(state[kind.lower() + "s"].items())]}, False
    if "user" in q or "role" in q:
        kind = "user" if "user" in q else "role"; owner = q[kind]
        found = state[kind + "s"].get(owner)
        if not found: raise No("NoSuchEntity", f"The {kind} with name {owner} cannot be found.")
        need(state, who, "iam:" + name, f"{me}{kind}/{owner}")
        if name in ("ListUserPolicies", "ListRolePolicies"): return {"PolicyNames": sorted(found["policies"])}, False
        if name == "GetRole": return {"Role": {"RoleName": owner, "Arn": f"{me}role/{owner}", "CreateDate": found["created"], "AssumeRolePolicyDocument": found["trust"]}}, False
        if name in ("GetUserPolicy", "GetRolePolicy"):
            if q["policy_name"] not in found["policies"]: raise No("NoSuchEntity", f"The {kind} policy with name {q['policy_name']} cannot be found.")
            return found["policies"][q["policy_name"]], False
        if name in ("PutUserPolicy", "PutRolePolicy"):
            validate(q["policy"]); found["policies"][q["policy_name"]] = q["policy"]; return None, True
        if name == "ListAccessKeys": return {"AccessKeyMetadata": [{"UserName": owner, "AccessKeyId": k, "Status": d["status"], "CreateDate": d["created"]} for k, d in found["keys"].items()]}, False
        if name in ("UpdateAccessKey", "DeleteAccessKey"):
            if q["key"] not in found["keys"]: raise No("NoSuchEntity", f"The Access Key with id {q['key']} cannot be found.")
            if name == "DeleteAccessKey": del found["keys"][q["key"]]
            elif q["status"] in ("Active", "Inactive"): found["keys"][q["key"]]["status"] = q["status"]
            else: raise No("ValidationError", "The status is Active or Inactive.")
            return None, True
    if name in ("DescribeInstances", "AssociateIamInstanceProfile"):
        need(state, who, "ec2:" + name)
        if name == "AssociateIamInstanceProfile":
            if q["instance"] not in state["instances"]: raise No("InvalidInstanceID.NotFound", f"The instance ID '{q['instance']}' does not exist")
            if q["profile"] not in state["roles"]: raise No("InvalidParameterValue", f"Value ({q['profile']}) for parameter iamInstanceProfile.name is invalid. There is no role with that name.")
            trust = many(state["roles"][q["profile"]]["trust"]["Statement"])
            if not any("ec2.amazonaws.com" in many(s["Principal"].get("Service", [])) for s in trust): raise No("InvalidParameterValue", f"The role {q['profile']} does not trust the machines (ec2.amazonaws.com), so a machine cannot take it.")
            state["instances"][q["instance"]]["role"] = q["profile"]
        return {"Instances": [{"InstanceId": i, "Name": d["name"], "PublicIpAddress": d["address"], "IamInstanceProfile": d["role"] or "none"} for i, d in state["instances"].items() if q.get("instance", i) == i]}, name != "DescribeInstances"
    raise No("InvalidAction", f"Nube cannot do {name}.")

def main():
    r = json.loads(sys.stdin.read())
    with open(STATE, "r+") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        state = json.load(f)
        # For the checks of the lab, and only from root: what would the answer be for this identity?
        if "trial" in r and (os.getuid() == 0 or not SYSTEM):
            out = []
            for t in r["trial"]:
                who = identity(state, *t["who"].split("/")) if t.get("who") else None
                context = {"aws:sourceip": "203.0.113.200", "aws:securetransport": "true", **t.get("context", {})}
                out.append(decide(state, who, t["action"], t["resource"], context)[0])
            return print(json.dumps(out))
        try:
            who, q = caller(state, r), json.loads(r["body"])
            answer, changed = run(state, who, q["operation"], q)
            if changed: f.seek(0); f.truncate(); json.dump(state, f)
            print(json.dumps({"answer": answer}))
        except No as e: print(json.dumps({"error": e.code, "text": str(e)}))

if __name__ == "__main__": main()
