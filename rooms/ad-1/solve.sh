cd ~/office
p() { pwsh -NoProfile -NonInteractive -Command "$1" </dev/null; }
echo "ticket=b"
echo "ou=$(p '(Get-ADUser nina).DistinguishedName' | cut -d, -f2 | cut -d= -f2)"
echo "hidden=$(p "(Get-ADGroupMember 'Domain Admins' -Recursive).SamAccountName" | grep -vxFf approved-admins.txt)"
echo "screen=$(p "(Import-Csv policies.csv | Where-Object LinkedTo -eq 'DC=lantern,DC=example' | Where-Object Setting -like '*screen*').Value")"
echo "helper=$(p "(Import-Csv rights.csv | Where-Object Over -eq Everybody).Group")"
echo "old=$(p "(Get-ADComputer -Filter * -Properties OperatingSystem | Where-Object OperatingSystem -like '*Windows 7*').Name")"
# These are worked out from the lesson, not from the machine.
echo "ldap=BE 636"
echo "again=F2"
