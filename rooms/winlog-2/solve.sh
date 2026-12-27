cd ~/trail
p() { pwsh -NoProfile -NonInteractive -Command "\$e = Get-Content sysmon.jsonl | ConvertFrom-Json; $1" </dev/null; }
echo "numbers=22 1 11 13"
echo "parent=C"
find="\$w = \$e | Where-Object EventID -eq 1 | Where-Object ParentImage -like '*\WINWORD.EXE' | Where-Object Image -notlike '*msedge.exe'"
echo "script=$(p "$find; \$w.CommandLine" | sed 's/.*\\//; s/"//')"
echo "document=$(p "$find; (\$e | Where-Object EventID -eq 1 | Where-Object ProcessGuid -eq \$w.ParentProcessGuid).CommandLine" | sed 's/.*\\//; s/"//')"
echo "decoded=$(p "$find; \$c = \$e | Where-Object EventID -eq 1 | Where-Object ParentProcessGuid -eq \$w.ProcessGuid; (Get-Content powershell.jsonl | ConvertFrom-Json | Where-Object Computer -eq \$c.Computer | Where-Object ProcessId -eq \$c.ProcessId).ScriptBlockText" | sed "s/.*from //; s/'.*//")"
echo "autostart=$(p "(\$e | Where-Object EventID -eq 13 | Where-Object TargetObject -like '*\CurrentVersion\Run\*' | Where-Object Details -like '*\Roaming\*').TargetObject" | sed 's/.*\\//')"
echo "talk=$(p "(\$e | Where-Object EventID -eq 3 | Where-Object Image -like '*\Roaming\*' | Select-Object DestinationIp -Unique).DestinationIp")"
echo "other=$(p "$find; \$d = (\$e | Where-Object EventID -eq 11 | Where-Object TargetFilename -like '*.docm'); (\$d | Where-Object Computer -ne \$w.Computer).Computer")"
# These are worked out from the lesson, not from the machine.
echo "fileless=B 4104"
