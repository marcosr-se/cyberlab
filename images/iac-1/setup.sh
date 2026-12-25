#!/bin/bash
# The files with which Lantern builds its cloud. The secrets are invented each time.
set -e
B=/home/student/building; cp -r /lab/building $B; rm -rf /lab/building
word() { echo "$(shuf -n1 -e violet tundra pepper canvas harbour)-$(shuf -n1 -e river window ladder orbit)-$(shuf -i 1000-9999 -n1)"; }
db=$(word); key=$(word); pay=$(word); boss=$(shuf -n1 -e mailer reports printer photos)
sed -i "s/DB_PASSWORD/$db/" $B/main.tf $B/terraform.tfstate; sed -i "s/BACKUP_SECRET/$key/" $B/terraform.tfstate
sed -i "s/PAY_SECRET/$(printf %s "$pay" | base64)/" $B/secret.yaml; sed -i "s/BOSS/$boss/" $B/roles.yaml
lab-answer state "$key"; lab-answer hidden "$pay"; lab-answer boss "$boss"
chown -R student:student $B
