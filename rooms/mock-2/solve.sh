cd ~/records
q() { kql --csv "$1" | tail -n +2 | tr -d '"'; }
n=0; while IFS=, read -r a b h u _; do c=$(q "Alerts | where TimeGenerated >= datetime($a) and TimeGenerated <= datetime($b) and Host == \"$h\" and User == \"$u\" | count"); n=$((n + c)); done < <(tail -n +2 changes.csv); echo "planned=$n"
echo "other=$(q 'Alerts | where Rule == "Many machines in little time" and Host != "scan-1" | project User')"
v=$(q 'Processes | where Parent == "winword.exe" and Program == "powershell.exe" | project User'); echo "opened=$v"
d=$(q "Mail | where Recipient == \"$v\" and Attachment endswith \".docm\" | project Sender"); echo "domain=${d#*@}"
c=$(q 'Processes | where Parent == "winword.exe" and Program == "powershell.exe" | project Command' | sed 's/.*-enc //' | base64 -d | tr -d '\0'); echo "download=$(sed 's|.*http://||; s|/.*||' <<< "$c")"
echo "task=$(q 'System | where Event == 4698 and Command contains "AppData" | project Name')"
a=$(q 'System | where Event == 1102 | project User'); echo "account=$a"; one=$(q 'System | where Event == 1102 | project Host'); echo "erased=$one"
from=$(grep "^$one," machines.csv | cut -d, -f2); two=$(q "Signins | where User == \"$a\" and Source == \"$from\" | project Host"); echo "hop=$two"
echo "folder=$(q "Processes | where Host == \"$two\" and Program == \"7z.exe\" and User == \"SYSTEM\" | project Command" | sed 's|.*Shares\\||')"
out="Network | where Host == \"$two\" and Program != \"backup.exe\""
echo "mega=$(($(q "$out | summarize sum(Bytes)") / 1000000))"; echo "leaves=$(q "$out | summarize min(TimeGenerated)" | cut -c12-19)"
echo "order=CADB"
