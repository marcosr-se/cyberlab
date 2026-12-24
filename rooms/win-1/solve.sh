cd ~/pc-reception
p() { pwsh -NoProfile -NonInteractive -Command "$1" </dev/null; }
echo "root=SYSTEM"
echo "system=$(p '(Import-Csv services.csv | Where-Object State -eq Running | Where-Object StartName -eq LocalSystem | Measure-Object).Count')"
echo "renamed=$(p "(Import-Csv users.csv | Where-Object SID -like '*-500').Name")"
echo "intruder=$(p '(Import-Csv groups.csv | Where-Object Group -eq Administrators | Where-Object Member -notin (Get-Content approved-admins.txt)).Member')"
echo "service=$(p "(Import-Csv services.csv | Where-Object PathName -notlike 'C:\\Windows\\*').Name")"
echo "autorun=$(p "(Import-Csv autoruns.csv | Where-Object Command -like '*Temp*').Name")"
