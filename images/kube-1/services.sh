#!/bin/bash
# The database (etcd) and the API server, as the user www. The first time, somebody uses them all morning.
as() { setpriv --reuid www --regid www --init-groups env HOME=/home/www "$@"; }
install -d -o www -g www /var/log/site; K=/srv/kube
(while true; do as etcd --data-dir $K/etcd --listen-client-urls http://127.0.0.1:2379 --advertise-client-urls http://127.0.0.1:2379 --listen-peer-urls http://127.0.0.1:2380 --log-level error >> /var/log/site/error.log 2>&1; sleep 1; done) &
(while true; do as kube-apiserver --advertise-address=10.13.37.10 --etcd-servers=http://127.0.0.1:2379 --service-account-issuer=https://lantern.example --service-account-key-file=$K/sa.key --service-account-signing-key-file=$K/sa.key \
  --service-cluster-ip-range=10.96.0.0/16 --authorization-mode=RBAC --token-auth-file=$K/tokens.csv --cert-dir=$K/certs --secure-port=6443 --allow-privileged=true \
  --audit-policy-file=$K/audit-policy.yaml --audit-log-path=$K/audit.log >> /var/log/site/error.log 2>&1; sleep 1; done) &
H=/home/student/.kube; export KUBECONFIG=$H/config
for _ in $(seq 120); do [ -s $K/certs/apiserver.crt ] && install -m 644 $K/certs/apiserver.crt $H/ca.crt && kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 0.2; done
for _ in $(seq 20); do kubectl get clusterrole cluster-admin view >/dev/null 2>&1 && break; sleep 0.3; done
kubectl apply -f /run/lab/cluster.json -f /home/student/web.yaml >/run/lab/load.log 2>&1 || kubectl apply -f /run/lab/cluster.json -f /home/student/web.yaml >>/run/lab/load.log 2>&1 || cat /run/lab/load.log >> /var/log/site/error.log
cp $H/config /run/lab/admin.conf
while read -r user what; do
  t=$(awk -F, -v u="$user" '$2 == u { print $1 }' /run/lab/tokens)
  kubectl --kubeconfig=/dev/null --server=https://localhost:6443 --certificate-authority=$H/ca.crt --token="$t" $what >/dev/null 2>&1; sleep 0.2
done < /run/lab/morning
sleep 0.3; install -o student -m 644 $K/audit.log /home/student/audit.log; rm -f /run/lab/morning /run/lab/tokens /run/lab/cluster.json
kubectl get pod web -n shop >/dev/null 2>&1 && kubectl get pod api -n payments >/dev/null 2>&1 && touch /run/lab/loaded
wait
