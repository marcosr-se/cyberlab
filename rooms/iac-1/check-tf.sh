python3 - <<'P'
import json, subprocess, sys
def no(m): print(m); sys.exit(1)
r = subprocess.run(["hcl2json", "/home/student/building/main.tf"], capture_output=True, text=True)
if r.returncode: no("Terraform cannot read main.tf:\n" + r.stderr.strip()[:300])
t = json.loads(r.stdout); res = t.get("resource", {})
def one(kind, name):
    if name not in res.get(kind, {}): no(f"There is no {kind} called {name} any more. It has to go on being there.")
    return res[kind][name][0]
b = one("aws_s3_bucket_public_access_block", "orders")
for k in ("block_public_acls", "ignore_public_acls", "block_public_policy", "restrict_public_buckets"):
    if b.get(k) is not True: no(f"The bucket of the orders can still be opened to everybody: {k} has to be true.")
doors = one("aws_security_group", "shop").get("ingress", []); doors = doors if isinstance(doors, list) else [doors]; seen = {}
for d in doors:
    who = d.get("cidr_blocks", []) + d.get("ipv6_cidr_blocks", []); f, l = d.get("from_port"), d.get("to_port")
    if any(w in ("0.0.0.0/0", "::/0") for w in who):
        if (f, l) != (443, 443): no(f"The whole internet can still knock at port {f}.")
        seen["shop"] = True
    elif f == 22 and l == 22 and who and all(w in ("${var.office}", "198.51.100.20/32") for w in who): seen["ada"] = True
if "shop" not in seen: no("The customers cannot get to port 443 any more, and the shop has to sell.")
if "ada" not in seen: no("Ada needs port 22 from the office. Put [var.office] in its cidr_blocks.")
d = one("aws_db_instance", "orders")
if d.get("publicly_accessible", False) is not False: no("The database still has an address on the internet: publicly_accessible.")
if d.get("storage_encrypted") is not True: no("The disk of the database is not encrypted: storage_encrypted.")
if d.get("manage_master_user_password") is not True:
    p = d.get("password")
    if not p: no("The database has no password, and nobody makes one. Put manage_master_user_password = true, or a variable.")
    if not (isinstance(p, str) and p.startswith("${var.")): no("The password of the database is still written in the file.")
    v = t.get("variable", {}).get(p[6:-1])
    if not v: no(f"The password comes from {p[2:-1]}, and there is no variable with that name.")
    if v[0].get("default"): no("The variable of the password has a default value, so it is still written in the file.")
    if v[0].get("sensitive") is not True: no("Write sensitive = true in the variable of the password, so that it does not come out on the screen.")
elif d.get("password"): no("With manage_master_user_password, take the line of the password away.")
print("Only the shop looks at the street, and the file keeps no secret.")
P
