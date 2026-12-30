one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
echo "group=Event Log Readers"
echo "blind=$(one 'ThreatReport | join kind=leftanti Rules on Technique | project Technique')"
echo "behavior=BehaviorInfo"
echo "scu=Security Compute Units"
