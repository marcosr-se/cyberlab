"""The cluster of Lantern, with a case that is new at each start. Writes what kubectl has to load, and prints the answers."""
import base64, json, random
R = random.SystemRandom()
accounts = [("tools", "backup"), ("tools", "metrics"), ("shop", "robot")]; ns, who = R.choice(accounts)
old, *rest = R.sample(["omar", "sven", "rita"], 3)
keys = R.sample(["bank-key", "card-key", "tax-key", "mail-key"], 4); taken = keys[0]
meta = lambda name, space=None, **k: {"name": name, **({"namespace": space} if space else {}), **k}
rbac = "rbac.authorization.k8s.io"; out = []
def add(kind, m, api="v1", **k): out.append({"apiVersion": api, "kind": kind, "metadata": m, **k})
def bind(name, space, role, subjects, kind="Role"):
    add("RoleBinding" if space else "ClusterRoleBinding", meta(name, space), rbac + "/v1", roleRef={"apiGroup": rbac, "kind": kind, "name": role}, subjects=subjects)
sa = lambda s, n: {"kind": "ServiceAccount", "namespace": s, "name": n}
person = lambda n: {"kind": "User", "name": n, "apiGroup": rbac}

for s in ("shop", "payments", "tools"): add("Namespace", meta(s)); add("ServiceAccount", meta("default", s))
for s, n in accounts + [("shop", "web"), ("payments", "api")]: add("ServiceAccount", meta(n, s))
for k in keys: add("Secret", meta(k, "payments"), type="Opaque", data={"key": base64.b64encode(f"{R.randbytes(12).hex()}".encode()).decode()})
add("Role", meta("see-pods", "payments"), rbac + "/v1", rules=[{"apiGroups": [""], "resources": ["pods"], "verbs": ["get", "list"]}])
add("Role", meta("viewer", "payments"), rbac + "/v1", rules=[{"apiGroups": ["*"], "resources": ["*"], "verbs": ["get", "list"]}])
for s, n in accounts: bind(f"{n}-looks", "payments", "viewer" if n == who else "see-pods", [sa(s, n)])
add("Role", meta("deployer", "payments"), rbac + "/v1", rules=[{"apiGroups": [""], "resources": ["pods"], "verbs": ["get", "list", "create", "delete"]}])
bind("leo-works", "payments", "deployer", [person("leo")])
bind("ada", None, "cluster-admin", [person("ada")], "ClusterRole"); bind("only-for-the-move", None, "cluster-admin", [person(old)], "ClusterRole")
# The role "view" is empty here: the program that fills it (the controller manager) is not in this machine
add("ClusterRole", meta("looks-at-pods"), rbac + "/v1", rules=[{"apiGroups": [""], "resources": ["pods"], "verbs": ["get", "list"]}])
for p in rest: bind(p, None, "looks-at-pods", [person(p)], "ClusterRole")
add("Pod", meta("api", "payments", labels={"app": "api"}), spec={"serviceAccountName": "api", "containers": [{"name": "api", "image": "registry.lantern.example/api:1.9.0", "ports": [{"containerPort": 8080}], "env": [{"name": "KEY", "valueFrom": {"secretKeyRef": {"name": taken, "key": "key"}}}]}]})
json.dump({"apiVersion": "v1", "kind": "List", "items": out}, open("/run/lab/cluster.json", "w"))
others = [a for a in accounts if a != (ns, who)]; R.shuffle(others)
with open("/run/lab/morning", "w") as f:  # who, verb and arguments: real calls, that the cluster writes in its audit log
    call = lambda a, *c: f.write(f"system:serviceaccount:{a[0]}:{a[1]} {' '.join(c)}\n")
    for a in others + [(ns, who)]: call(a, "get", "pods", "-n", "payments")
    call(others[0], "get", "secret", keys[1], "-n", "payments")
    f.write("leo get pods -n payments\n")
    call((ns, who), "get", "secrets", "-n", "shop"); call((ns, who), "get", "pod", "api", "-n", "payments"); call((ns, who), "get", "secret", taken, "-n", "payments")
    call(others[1], "get", "pods", "-n", "payments"); f.write("leo get pod api -n payments\n")
with open("/run/lab/tokens", "w") as f:
    f.write('ADMIN,ada,1,"system:masters"\n')
    for s, n in accounts: f.write(f'{R.randbytes(16).hex()},system:serviceaccount:{s}:{n},{n},"system:serviceaccounts,system:serviceaccounts:{s}"\n')
    f.write(f"{R.randbytes(16).hex()},leo,2\n")
open("/run/lab/case", "w").write(f"{ns};{who};{old};{' '.join(rest)}\n")
print(f"who={who}\nold={old}\ntaken={taken}")
