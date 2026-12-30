cd /home/student
cat > spray.yaml <<'Q'
name: Password spray against Entra ID
kind: Scheduled
severity: High
tactics: [CredentialAccess]
relevantTechniques: [T1110]
queryFrequency: 1h
queryPeriod: 4h
triggerOperator: gt
triggerThreshold: 0
query: |
  let offices = _GetWatchlist("offices") | project IPAddress;
  SigninLogs
  | where ResultType == "50126" and IPAddress !in (offices)
  | summarize People = dcount(UserPrincipalName) by IPAddress
  | where People >= 10
entityMappings:
  - entityType: IP
    fieldMappings:
      - identifier: Address
        columnName: IPAddress
eventGroupingSettings:
  aggregationKind: AlertPerResult
incidentConfiguration:
  createIncident: true
  groupingConfiguration:
    enabled: true
    lookbackDuration: 5h
    matchingMethod: AllEntities
Q
cat > automation.yaml <<'Q'
- name: Penetration test
  order: 1
  expires: 2027-03-13
  conditions:
    - { property: IPAddress, operator: Equals, values: [198.51.100.7] }
  actions:
    - { type: ModifyProperties, status: Closed, classification: BenignPositive }

- name: Block the address
  order: 2
  conditions:
    - { property: IncidentSeverity, operator: Equals, values: [High] }
    - { property: IncidentStatus, operator: NotEquals, values: [Closed] }
  actions:
    - { type: ModifyProperties, owner: Vera }
    - { type: RunPlaybook, playbook: Block-Address-v2 }
Q
sentinel-try rule spray.yaml; sentinel-try automation automation.yaml
