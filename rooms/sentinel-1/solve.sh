one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
echo "role=Microsoft Sentinel Responder"
echo "biggest=$(one 'Usage | where TimeGenerated > ago(1d) and IsBillable == true | summarize MB = sum(Quantity) by DataType | top 1 by MB')"
echo "unseen=$(one 'Heartbeat | where TimeGenerated > ago(1h) | distinct Computer | join kind=leftanti SecurityEvent on Computer')"
echo "twice=$(one 'Syslog | where SyslogMessage has "CEF:0" | count')"
echo "remediation=remediation task"
