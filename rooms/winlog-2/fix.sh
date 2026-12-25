cd /home/student/trail
python3 - <<'P'
s = open("config.xml").read()
s = s.replace('        <ParentImage condition="contains">\\Office16\\</ParentImage>\n', "")
s = s.replace('        <DestinationPort condition="is">80</DestinationPort>\n', '        <Image condition="end with">\\powershell.exe</Image>\n        <Image condition="begin with">C:\\Users\\</Image>\n        <DestinationPort condition="is">80</DestinationPort>\n')
s = s.replace("\\CurrentVersion\\RunOnce\\", "\\CurrentVersion\\Run")
open("config.xml", "w").write(s)
P
chown student:student config.xml
