c=/home/student/trail/config.xml; d=$(mktemp -d); n=0
p='C:\\Program Files\\Microsoft Office\\root\\Office16\\'; s='C:\\Windows\\System32\\'; e='C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe'; r='Software\\Microsoft\\Windows\\CurrentVersion\\'
ev() { printf '{"EventRecordID": "%s", "EventID": %s, "User": "LANTERN\\\\\\\\zoe", %s}\n' "$1" "$2" "$3"; }
start() { ev "$1" 1 "\"Image\": \"$2\", \"CommandLine\": \"$2\", \"ParentImage\": \"$3\", \"ParentCommandLine\": \"$3\""; }
net() { ev "$1" 3 "\"Image\": \"$2\", \"DestinationIp\": \"192.0.2.9\", \"DestinationPort\": $3"; }
reg() { ev "$1" 13 "\"EventType\": \"SetValue\", \"Image\": \"$2\", \"TargetObject\": \"$3\""; }
{ start office1 "${s}wscript.exe" "${p}WINWORD.EXE"; start office2 "${s}cmd.exe" "${p}EXCEL.EXE"; start office3 "${s}mshta.exe" "${p}OUTLOOK.EXE"
  start tree1 "${s}WindowsPowerShell\\\\v1.0\\\\powershell.exe" "${s}wscript.exe"; start tree2 "${s}whoami.exe" "${s}cmd.exe"; start tree3 "${s}svchost.exe" "${s}services.exe"
  net out1 "${s}WindowsPowerShell\\\\v1.0\\\\powershell.exe" 443; net out2 'C:\\Users\\zoe\\AppData\\Roaming\\TimeKeeper\\timekeep.exe' 443; net out3 'C:\\Users\\zoe\\AppData\\Roaming\\TimeKeeper\\timekeep.exe' 8080
  net busy1 "$e" 443; net busy2 "${p}OUTLOOK.EXE" 443
  reg run1 "${s}WindowsPowerShell\\\\v1.0\\\\powershell.exe" "HKU\\\\S-1-5-21-1-2-3-1190\\\\${r}Run\\\\TimeKeeper"; reg run2 "${s}reg.exe" "HKLM\\\\${r}Run\\\\TimeKeeper"; reg run3 "${s}reg.exe" "HKLM\\\\${r}RunOnce\\\\TimeKeeper"
  reg quiet1 'C:\\Windows\\explorer.exe' "HKU\\\\S-1-5-21-1-2-3-1190\\\\${r}Explorer\\\\RecentDocs\\\\.pdf\\\\4"; reg quiet2 "${s}svchost.exe" 'HKLM\\System\\CurrentControlSet\\Services\\bam\\State\\UserSettings\\S-1-5-21-1-2-3-1190\\a.exe'
  ev lib 7 "\"Image\": \"$e\", \"ImageLoaded\": \"${s}ntdll.dll\", \"Signed\": \"true\", \"Signature\": \"Microsoft Windows\""
  ev file 11 "\"Image\": \"${s}wscript.exe\", \"TargetFilename\": \"C:\\\\Users\\\\zoe\\\\AppData\\\\Roaming\\\\TimeKeeper\\\\timekeep.exe\""
  ev name 22 "\"Image\": \"${s}wscript.exe\", \"QueryName\": \"quiet-lake8.example\", \"QueryStatus\": \"0\""; } > "$d/log"
got=$(sysmon-try --ids $c "$d/log" 2>&1) || { echo "$got"; exit 1; }
yes() { grep -qx "$1" <<< "$got"; }
for i in 1 2 3; do yes office$i || { echo "Block 1: when Office starts another program, nobody writes it down. That is how it all began today."; exit 1; }; done
for i in 1 2 3; do yes tree$i || { echo "Block 1: Office is seen, but the tree is cut: other programs that start are not written any more. Leave the block as exclude, and take out only what is too much."; exit 1; }; done
yes run1 && yes run2 || { echo "Block 13: when something is written in the key Run, nobody sees it. Look for the text that comes before the name of the value, for one user and for the whole computer."; exit 1; }
yes run3 || { echo "Block 13: Run is seen, but RunOnce was seen before, and now it is not."; exit 1; }
yes quiet1 || yes quiet2 && { echo "Block 13: it writes too much of the registry. There are hundreds a day that say nothing."; exit 1; }
yes out1 || { echo "Block 3: PowerShell talks to the outside by the port 443, and nobody sees it."; exit 1; }
yes out2 && yes out3 || { echo "Block 3: a program that lives in the folder of a person (C:\\Users\\...) talks to the outside, and nobody sees it. Do not look at the port: look at who talks."; exit 1; }
yes busy1 || yes busy2 && { echo "Block 3: the browser and the mail are written too, and they are almost all of the conversations. In 200 computers, that is a lot of paper."; exit 1; }
yes lib && { echo "Block 7: the libraries are written, and there are thousands. Leave that block empty."; exit 1; }
yes file && yes name || { echo "Blocks 11 and 22 were good: new programs and strange names were written. Put them back as they were."; exit 1; }
echo "The chain is seen from end to end, and the browser, the mail and the libraries stay out."
