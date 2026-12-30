set -e
IFS=';' read -r ns who old rest < /run/lab/case; export KUBECONFIG=/run/lab/admin.conf; cd /home/student
kubectl delete clusterrolebinding only-for-the-move
kubectl delete rolebinding "$who-looks" -n payments
kubectl create rolebinding "$who-looks" -n payments --role=see-pods --serviceaccount="$ns:$who"
kubectl label namespace shop pod-security.kubernetes.io/enforce=restricted
cat > web.yaml <<'Y'
apiVersion: v1
kind: Pod
metadata:
  name: web
  namespace: shop
  labels:
    app: web
spec:
  serviceAccountName: web
  automountServiceAccountToken: false
  containers:
    - name: web
      image: registry.lantern.example/shop:2.4.1
      ports:
        - containerPort: 8080
      securityContext:
        allowPrivilegeEscalation: false
        runAsNonRoot: true
        capabilities:
          drop: ["ALL"]
        seccompProfile:
          type: RuntimeDefault
Y
kubectl delete pod web -n shop
kubectl apply -f web.yaml
cat >> wall.yaml <<'Y'
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: web-to-api
  namespace: payments
spec:
  podSelector:
    matchLabels:
      app: api
  policyTypes: ["Ingress"]
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: shop
          podSelector:
            matchLabels:
              app: web
      ports:
        - port: 8080
Y
kubectl apply -f wall.yaml
