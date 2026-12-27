cd ~/logs
p() { pwsh -NoProfile -NonInteractive -Command "\$e = Import-Csv events.csv; $1" </dev/null; }
echo "number=4625"
s=$(p "(\$e | Where-Object Id -eq 4625 | Where-Object Address -ne '-' | Select-Object Address, User -Unique | Group-Object Address | Sort-Object Count | Select-Object -Last 1).Name"); echo "spray=$s"
echo "inside=$(p "(\$e | Where-Object Address -eq '$s' | Where-Object Id -eq 4624 | Select-Object -First 1).User")"
echo "remote=$(p "(\$e | Where-Object Address -eq '$s' | Where-Object LogonType -eq 10).Time" | cut -d' ' -f2)"
echo "service=$(p "(\$e | Where-Object Id -eq 7045 | Where-Object Detail -like '*Public*').Detail" | sed 's/.*installed: //; s/ - .*//')"
echo "clear=$(p "(\$e | Where-Object Id -eq 1102).Time" | cut -d' ' -f2)"
echo "office=$(p "(\$e | Where-Object Id -eq 4688 | Where-Object Parent -like '*WINWORD*').Computer")"
echo "word=$(p "\$t = (\$e | Where-Object Detail -like '*-EncodedCommand*').Detail.Split(' ')[-1]; [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String(\$t))" | cut -d"'" -f2)"
# These are worked out from the lesson, not from the machine.
echo "hole=BC"
echo "lockout=CBDA"
