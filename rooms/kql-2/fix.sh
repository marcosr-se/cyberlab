cat > /home/student/detection.kql <<'Q'
let office = dynamic(["winword.exe", "excel.exe", "powerpnt.exe", "outlook.exe"]);
let shells = dynamic(["powershell.exe", "cmd.exe", "wscript.exe"]);
DeviceProcessEvents
| where InitiatingProcessFileName in~ (office) and FileName in~ (shells)
| project Timestamp, DeviceId, ReportId, DeviceName, AccountUpn, InitiatingProcessFileName, FileName, ProcessCommandLine
Q
kql -f /home/student/detection.kql
