one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
echo "kind=NRT"
echo "late=$(one 'SigninLogs | extend Late = datetime_diff("minute", ingestion_time(), TimeGenerated) | summarize max(Late)')"
echo "fallen=$(one 'let offices = _GetWatchlist("offices") | project IPAddress; let bad = SigninLogs | where ResultType == "50126" and IPAddress !in (offices) | summarize People = dcount(UserPrincipalName) by IPAddress | where People >= 10; SigninLogs | where ResultType == "0" | join kind=inner bad on IPAddress | distinct UserPrincipalName' | cut -d@ -f1)"
echo "permission=Microsoft Sentinel Automation Contributor"
echo "flighting=Flighting"
