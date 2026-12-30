export KUBECONFIG=/run/lab/admin.conf
[ "$(kubectl get ns shop -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)" = restricted ] || { echo "The room shop does not have the label enforce=restricted, so it accepts any pod."; exit 1; }
printf 'apiVersion: v1\nkind: Pod\nmetadata: {name: lab-bad, namespace: shop}\nspec: {containers: [{name: a, image: x, securityContext: {privileged: true}}]}\n' | kubectl apply --dry-run=server -f - >/dev/null 2>&1 && { echo "The label is there, but shop has just accepted a pod with privileged: true."; exit 1; }
kubectl get pod web -n shop -o json 2>/dev/null | python3 -c '
import json, sys
def no(why): print(why); sys.exit(1)
try: p = json.load(sys.stdin)
except ValueError: no("There is no pod web in shop. The shop is closed! Send your file with kubectl apply.")
s = p["spec"]; c = s["containers"][0]
if c["image"] != "registry.lantern.example/shop:2.4.1" or p["metadata"].get("labels", {}).get("app") != "web": no("The pod web has another image, or it has lost its label app: web.")
if (c.get("securityContext") or {}).get("privileged"): no("The pod web that is there is still the old one, with privileged: true. The label only looks at the new ones: delete it, and create it again.")
if s.get("automountServiceAccountToken") is not False: no("The pod web still receives a key of the cluster, and a website never speaks to the cluster. automountServiceAccountToken: false")
' || exit 1
kubectl get pod web -n shop -o json | python3 -c 'import json,sys; p=json.load(sys.stdin); p["metadata"]={"name":"lab-try","namespace":"shop"}; p.pop("status",None); print(json.dumps(p))' | kubectl apply --dry-run=server -f - >/dev/null 2>/run/lab/why || { echo "The pod web that is there would not be accepted today:"; cut -c1-400 /run/lab/why; exit 1; }
echo "shop refuses the pods that take the walls down, and the website is there, with its walls."
