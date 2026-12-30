cd /home/student
printf 'start: 2027-03-09\nend: 2027-03-10\noperations: [MailItemsAccessed]\nusers: [mia@lantern.example]\n' > audit.yaml
D=$(kql --json 'EmailEvents | where Subject startswith "Shared with you: Budget" or Subject startswith "Reminder: Budget" | extend D = tostring(split(SenderFromAddress, "@")[1]) | distinct D' | python3 -c 'import json,sys; print(json.load(sys.stdin)["rows"][0]["D"])')
echo "subject:\"Budget 2027\" AND from:$D" > search.txt
cat > tuning.yaml <<'Q'
name: The inventory of Hugo
conditions:
  - { property: Title, operator: Equals, value: "Suspicious PowerShell command line" }
  - { property: Account, operator: Equals, value: svc-inventory }
  - { property: CommandLine, operator: Equals, value: 'powershell.exe -File C:\IT\inventory.ps1' }
action: Resolve alert
Q
one() { kql --json "$1" | python3 -c 'import json,sys; print(list(json.load(sys.stdin)["rows"][0].values())[0])'; }
A=$(one 'AlertInfo | where Title has "DCSync" | join kind=inner AlertEvidence on AlertId | where EntityType == "User" | project AccountUpn')
cat >> response.csv <<Q
User,mia@lantern.example,RevokeSessions
App,$(one 'CloudAppEvents | where ActionType == "Consent to application." and AccountDisplayName == "Mia" | project ObjectName'),DisableApp
User,$A,DisableUser
Device,$(one "IdentityLogonEvents | where AccountUpn == \"$A\" and DeviceName startswith \"lt-\" | distinct DeviceName"),Isolate
Email,search.txt,SoftDelete
Q
cat response.csv
