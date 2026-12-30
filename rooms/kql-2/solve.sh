one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
echo "table=UrlClickEvents"
echo "recent=$(one 'SigninLogs | where TimeGenerated > ago(6h) and ResultType != "0" | count')"
echo "exposed=$(one 'DeviceInfo | summarize arg_max(Timestamp, ExposureLevel) by DeviceName | where ExposureLevel == "High" | count')"
echo "outside=$(one 'CloudAppEvents | where ActionType == "New-InboxRule" | mv-expand P = RawEventData.Parameters | where P.Name == "ForwardTo" and P.Value !endswith "@lantern.example" | project AccountDisplayName')"
echo "clicks=$(one 'let bad = EmailEvents | where Subject == "Invoice 4471 is overdue"; UrlClickEvents | where ActionType == "ClickAllowed" | join kind=inner bad on NetworkMessageId | count')"
echo "silent=$(one 'DeviceInfo | distinct DeviceName | join kind=leftanti (DeviceProcessEvents | where Timestamp > ago(1d)) on DeviceName')"
S='let bad = EmailEvents | where Subject == "Invoice 4471 is overdue"; let clicks = UrlClickEvents | where ActionType == "ClickAllowed" | join kind=inner bad on NetworkMessageId | project ClickTime = Timestamp, AccountUpn; DeviceProcessEvents | join kind=inner clicks on AccountUpn | where Timestamp between (ClickTime .. 10m) and FileName == "powershell.exe" | distinct DeviceName'
echo "laptop=$(one "$S")"
echo "address=$(one "DeviceNetworkEvents | where DeviceName == \"$(one "$S")\" and InitiatingProcessFileName == \"powershell.exe\" | distinct RemoteIP")"
