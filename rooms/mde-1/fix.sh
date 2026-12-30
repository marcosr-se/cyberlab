cd /home/student
cat > groups.yaml <<'Q'
- name: Critical
  rank: 1
  automation: semi-all
  access: Critical-Ops
  match: { tag: "critical" }

- name: Servers
  rank: 2
  automation: semi-all
  access: Infrastructure
  match: { os: "WindowsServer*" }

- name: Everything
  rank: 3
  automation: full
  access: Helpdesk
  match: { name: "*" }
Q
P=$(kql --json 'DeviceEvents | where ActionType == "AsrOfficeChildProcessAudited" and FolderPath startswith "C:\\Program Files" | distinct FolderPath' | python3 -c 'import json,sys; print(json.load(sys.stdin)["rows"][0]["FolderPath"])')
python3 - "$P" <<'Q'
import sys, yaml
d = yaml.safe_load(open("asr.yaml"))
for x in d.values(): x["mode"] = "Block"
d["Block all Office applications from creating child processes"]["exclusions"] = [sys.argv[1]]
yaml.safe_dump(d, open("asr.yaml", "w"), sort_keys=False)
Q
l() { runuser -u student -- env HOME=/home/student live-response lt-leo "$@"; }
F=$(l processes | grep Roaming | sed 's/.*\(C:.*\)/\1/'); N=$(l processes | awk '/Roaming/{print $1}')
T=$(grep -h Hidden package/Scheduled*/ScheduledTasks.csv | cut -d'"' -f2)
l getfile "$F"; l remediate scheduledtask "$T"; l remediate registry 'HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run\Helper'
IP=$(l connections | awk -v p="$N" '$1==p{print $3}' | cut -d: -f1)
l remediate process "$N"; l remediate file "$F"; l remediate file 'C:\ProgramData\cache.dat'
echo "FileSha256,$(sha256sum evidence/*.exe | cut -d' ' -f1),BlockAndRemediate,False program for meetings" >> indicators.csv
echo "IpAddress,$IP,Block,Where the false program calls" >> indicators.csv
