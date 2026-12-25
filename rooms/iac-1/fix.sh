cd /home/student/building
python3 - <<'P'
s = open("main.tf").read()
s = s.replace("block_public_policy     = false", "block_public_policy     = true").replace("restrict_public_buckets = false", "restrict_public_buckets = true")
a, b = s.split('description = "Ada looks after the machine"'); s = a + 'description = "Ada looks after the machine"' + b.replace('["0.0.0.0/0"]', "[var.office]", 1)
s = s.replace("storage_encrypted   = false", "storage_encrypted   = true").replace("publicly_accessible = true", "publicly_accessible = false")
s = "".join('  manage_master_user_password = true\n' if l.startswith("  password ") else l for l in s.splitlines(True))
open("main.tf", "w").write(s)
y = open("shop.yaml").read(); y = y[:y.index("          volumeMounts:")]
y = y.replace("shop:latest", "shop:2.4.1").replace("            privileged: true\n", '            runAsNonRoot: true\n            allowPrivilegeEscalation: false\n            readOnlyRootFilesystem: true\n            capabilities:\n              drop: ["ALL"]\n')
open("shop.yaml", "w").write(y)
P
