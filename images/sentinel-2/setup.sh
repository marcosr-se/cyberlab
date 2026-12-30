#!/bin/bash
# gen.py invents two days, and prints the answers. /run/lab/other has two more days, for the checks.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer late "$(got late)"
lab-answer fallen "$(got fallen)"
install -d -m 700 /run/lab/other
python3 /lab/gen.py /run/lab/other > /dev/null
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables /srv/incidents.json
cat > $H/spray.yaml <<'Q'
name: Password spray against Entra ID
kind: Scheduled
severity: High
tactics: [CredentialAccess]
relevantTechniques: [T1110]
queryFrequency: 1h
queryPeriod: 1h
triggerOperator: gt
triggerThreshold: 0
query: |
  SigninLogs
  | where ResultType == "50126"
  | summarize People = dcount(UserPrincipalName) by IPAddress
  | where People >= 10
entityMappings: []
eventGroupingSettings:
  aggregationKind: SingleAlert
incidentConfiguration:
  createIncident: true
  groupingConfiguration:
    enabled: false
    lookbackDuration: 5h
    matchingMethod: AllEntities
Q
cat > $H/automation.yaml <<'Q'
- name: Block the address
  order: 1
  conditions:
    - { property: IncidentSeverity, operator: Equals, values: [High] }
  actions:
    - { type: ModifyProperties, owner: Vera }
    - { type: RunPlaybook, playbook: Block-Address-v1 }

- name: Penetration test
  order: 2
  conditions:
    - { property: IncidentTitle, operator: Contains, values: [scan] }
  actions:
    - { type: ModifyProperties, status: Closed, classification: BenignPositive }
Q
mkdir -p $H/playbooks
book() { cat > $H/playbooks/$1.json <<Q
{
  "definition": {
    "triggers": { "$2": { "type": "ApiConnectionWebhook" } },
    "actions": {
      "Get_the_addresses": { "type": "ApiConnection", "runAfter": {} },
      "For_each_address": { "type": "Foreach", "runAfter": { "Get_the_addresses": ["Succeeded"] } },
      "Write_a_comment_in_the_incident": { "type": "ApiConnection", "runAfter": { "For_each_address": ["Succeeded"] } }
    }
  }
}
Q
}
book Block-Address-v1 Microsoft_Sentinel_alert; book Block-Address-v2 Microsoft_Sentinel_incident
cat > $H/NOTES.txt <<'N'
THE RULE (spray.yaml)
  A password spray is ten different people or more, from one address, with a wrong password.
  Less than ten is normal: in a train or in a hotel, many people share one address.
  Our offices also share one, and on Mondays half of them fail. They are in the watchlist "offices".
  Of each attack I want ONE incident, and to see the address in it.

THE AUTOMATION (automation.yaml)
  A company is testing us from 198.51.100.7, until 12 March. What comes from there is closed alone,
  as BenignPositive. From the 13th on, it is an incident like the others.
  The test must never start the playbook: it would block them, and we pay them by the day.
  All the other incidents of severity High go to Vera, and the playbook blocks the address.
                                                                              Nina
N
chown -R student:student $H
