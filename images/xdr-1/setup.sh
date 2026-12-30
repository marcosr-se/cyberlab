#!/bin/bash
# gen.py invents the week, and prints the answers. What the checks need stays in /run/lab.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer account "$(got account)"
lab-answer app "$(got app)"
lab-answer read "$(got read)"
lab-answer device "$(got device)"
install -d -m 700 /run/lab; mv /srv/xdr/secret.json /run/lab/
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables /srv/xdr
cat > $H/search.txt <<'Q'
# KeyQL. Find the emails of the attack, and only those
subject:"Budget 2027"
Q
cat > $H/tuning.yaml <<'Q'
name: The inventory of Hugo
conditions:
  - { property: Title, operator: Equals, value: "Suspicious PowerShell command line" }
action: Hide alert
Q
cat > $H/audit.yaml <<'Q'
start: 2026-06-01
end: 2027-03-10
operations: []
users: []
Q
cat > $H/response.csv <<'Q'
Entity,Value,Action
User,mia@lantern.example,ResetPassword
Q
cat > $H/NOTES.txt <<'N'
This morning there are four new alerts that matter, from four different products.
Vera thinks that they are four problems. I think that it is one, and that it began with Mia.

THE EMAILS     Vera really sent a "Budget 2027" last week. Do not take that one from people.
THE NOISE      Each night, svc-inventory starts  powershell.exe -File C:\IT\inventory.ps1  in all the laptops.
               I do not want to see those alerts in the queue, but I want to be able to count them.
                                                                              Nina
N
chown -R student:student $H
