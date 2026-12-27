cd ~/office
one() { tail -n +2 | head -1 | cut -d, -f"$1"; }
d=$(kql --csv 'SigninLogs | where Location != "ES" | summarize Good = countif(ResultType == "0"), Bad = countif(ResultType == "500121"), First = min(TimeGenerated) by IPAddress | where Good > 0 and First > datetime(2027-10-04)' | one 1); echo "door=$d"
echo "prompts=$(kql --csv "SigninLogs | where IPAddress == \"$d\" and ResultType == \"500121\" | count" | one 1)"
echo "old=$(kql --csv 'SigninLogs | where ClientAppUsed == "Authenticated SMTP" and ResultType == "0" | summarize count() by UserPrincipalName' | tail -n +2 | grep -v printer | cut -d@ -f1)"
echo "app=$(kql --csv 'AuditLogs | where OperationName == "Consent to application" and TargetResources has "Mail.Read" and InitiatedBy != "ada@lantern.example" | project TargetResources' | tail -n +2 | cut -d: -f1)"
echo "folder=$(kql --csv "OfficeActivity | where Operation == \"New-InboxRule\" and ClientIP == \"$d\" | project Parameters" | tail -n +2 | sed 's/.*MoveToFolder=//; s/;.*//')"
cut -d, -f2 suppliers.csv > ~/good.txt; echo "invoice=$(grep -v -F -f ~/good.txt invoices.csv | grep '^[0-9]' | cut -d, -f1)"
echo "file=$(kql --csv 'OfficeActivity | where Operation == "AnonymousLinkUsed" and not(OfficeObjectId has "Press") | summarize Addresses = dcount(ClientIP) by OfficeObjectId | sort by Addresses desc | take 1' | one 1)"
echo "order=BCDA"
# These are worked out from the lesson, not from the machine.
echo "health=AF"
