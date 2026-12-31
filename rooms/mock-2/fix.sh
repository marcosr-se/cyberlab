cat > /home/student/hunt.kql <<'T'
Processes
| where Parent in ("winword.exe", "excel.exe", "outlook.exe")
| where Program in ("powershell.exe", "cmd.exe", "wscript.exe", "mshta.exe")
| project TimeGenerated, Host, User, Parent, Program, Command
T
