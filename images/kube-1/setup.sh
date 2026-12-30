#!/bin/bash
set -e
python3 /lab/gen.py > /run/lab/new
got() { sed -n "s/^$1=//p" /run/lab/new; }
lab-answer who "$(got who)"
lab-answer old "$(got old)"
lab-answer taken "$(got taken)"
rm -f /run/lab/new /lab/gen.py
admin=$(openssl rand -hex 16); sed -i "s/^ADMIN,/$admin,/" /run/lab/tokens
install -d -o www -g www -m 700 /srv/kube; cp /run/lab/tokens /srv/kube/tokens.csv; cp /lab/audit-policy.yaml /srv/kube/
openssl genrsa -out /srv/kube/sa.key 2048 2>/dev/null; chown -R www:www /srv/kube
install -d -o student -g student -m 700 /home/student/.kube
cat > /home/student/.kube/config <<K
apiVersion: v1
kind: Config
clusters: [{name: lantern, cluster: {server: "https://localhost:6443", certificate-authority: /home/student/.kube/ca.crt}}]
users: [{name: ada, user: {token: $admin}}]
contexts: [{name: lantern, context: {cluster: lantern, user: ada}}]
current-context: lantern
K
chown student: /home/student/.kube/config; chmod 600 /home/student/.kube/config
cat > /home/student/NOTES.txt <<'N'
The cluster of Lantern has three rooms: shop, payments and tools. You are using my account, so be careful.

- I am the only person who has to be cluster-admin.
- backup, metrics and robot are three programs. All of them need to see the list of the pods of payments,
  and nothing else in there.
- The website (shop, app=web) has to reach the api of payments (app=api), on port 8080. Nobody else.
- This cluster is only the office. It has no nodes, so every pod stays "Pending". For our work it is enough.
                                                                              Ada
N
chown student: /home/student/NOTES.txt
