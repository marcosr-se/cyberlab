export HOME=/home/student; cd ~/office
pwsh -NoProfile -NonInteractive -Command '
$ErrorActionPreference = "Stop"
Remove-ADGroupMember "Domain Admins" -Members "IT Support" -Confirm:$false
Add-ADGroupMember "Domain Admins" -Members carla
$left = (Import-Csv left.csv).Name
Get-ADUser -Filter * | Where-Object Enabled -eq True | Where-Object Name -in $left | Disable-ADAccount' </dev/null
