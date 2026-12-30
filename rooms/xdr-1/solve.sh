one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
echo "product=Microsoft Defender for Identity"
echo "account=$(one 'AlertInfo | where Title has "DCSync" | join kind=inner AlertEvidence on AlertId | where EntityType == "User" | project AccountUpn' | cut -d@ -f1)"
echo "app=$(one 'CloudAppEvents | where ActionType == "Consent to application." and AccountDisplayName == "Mia" | project ObjectName')"
echo "read=$(one 'MicrosoftGraphActivityLogs | where Scopes has "offline_access" and ResponseStatusCode == 200 and RequestUri contains "/messages/" | summarize dcount(RequestUri)')"
A=$(one 'AlertInfo | where Title has "DCSync" | join kind=inner AlertEvidence on AlertId | where EntityType == "User" | project AccountUpn')
echo "device=$(one "IdentityLogonEvents | where AccountUpn == \"$A\" and DeviceName startswith \"lt-\" | distinct DeviceName")"
echo "days=180"
