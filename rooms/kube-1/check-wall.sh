export KUBECONFIG=/run/lab/admin.conf
kubectl get networkpolicy -n payments -o json 2>/dev/null | python3 -c '
import json, sys
def no(why): print(why); sys.exit(1)
try: policies = [p["spec"] for p in json.load(sys.stdin)["items"]]
except ValueError: no("I cannot read the policies of payments.")
if not policies: no("payments has no NetworkPolicy, so every pod of the cluster can reach it.")
def fits(sel, labels):
    if sel is None: return True
    for e in sel.get("matchExpressions") or []:
        v = labels.get(e["key"]); ok = {"In": v in e.get("values", []), "NotIn": v not in e.get("values", []), "Exists": v is not None, "DoesNotExist": v is None}[e["operator"]]
        if not ok: return False
    return all(labels.get(k) == v for k, v in (sel.get("matchLabels") or {}).items())
def enters(space, app, port, to):
    mine = [p for p in policies if "Ingress" in p.get("policyTypes", ["Ingress"]) and fits(p.get("podSelector"), {"app": to})]
    if not mine: return True
    for p in mine:
        for r in p.get("ingress") or []:
            if r.get("ports") and not any(q.get("port") in (None, port) and q.get("protocol", "TCP") == "TCP" for q in r["ports"]): continue
            if not r.get("from"): return True
            for f in r["from"]:
                if "ipBlock" in f: no("The addresses of the pods change each day. Choose them by their labels, and not with an ipBlock.")
                if "namespaceSelector" in f: there = fits(f["namespaceSelector"], {"kubernetes.io/metadata.name": space})
                else: there = space == "payments"
                if there and fits(f.get("podSelector"), {"app": app}): return True
    return False
if enters("tools", "backup", 8080, "other"): no("A new pod of payments, with another label, would be open to everybody. The policy nobody closes the whole room: apply it too.")
if not enters("shop", "web", 8080, "api"): no("The website (shop, app=web) cannot reach the api on port 8080, and nobody can pay.")
if enters("shop", "robot", 8080, "api"): no("Any pod of shop reaches the api, and not only the website. Look at the dashes: one line with a dash is one permission by itself.")
if enters("tools", "web", 8080, "api"): no("A pod of tools that calls itself app=web reaches the api. The room and the label have to be in the same element of the list, with only one dash.")
if enters("payments", "web", 8080, "api"): no("A pod inside payments reaches the api only with the label app=web. It has to be the one of shop.")
if enters("shop", "web", 5432, "api"): no("The website reaches the api on any port. It only needs 8080.")
' || exit 1
echo "One door, for one program, on one port."
