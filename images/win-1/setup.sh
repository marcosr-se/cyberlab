#!/bin/bash
# Exports from an invented Windows computer, different on every start.
set -e
D=/home/student/pc-reception; mkdir -p $D; cd $D
base="S-1-5-21-$(shuf -i 1000000000-2000000000 -n1)-$(shuf -i 100000000-900000000 -n1)-$(shuf -i 1000000000-2000000000 -n1)"
mapfile -t names < <(shuf -e mia leo sara tom nina omar vera hugo)

renamed=$(shuf -n1 -e frontdesk printer-user oldlaptop kiosk)
{
  echo '"Name","SID","Enabled","LastLogon"'
  { echo "\"$renamed\",\"$base-500\",\"True\",\"2026-12-23 08:02\""
    echo "\"Guest\",\"$base-501\",\"False\",\"\""
    rid=1000; for n in "${names[@]}"; do rid=$((rid + 1)); echo "\"$n\",\"$base-$rid\",\"True\",\"2026-12-$(shuf -i 10-23 -n1) 0$(shuf -i 7-9 -n1):$(shuf -i 10-59 -n1)\""; done
  } | shuf
} > users.csv
lab-answer renamed "$renamed"

intruder=${names[0]}
printf '%s\n' "$renamed" "${names[1]}" "${names[2]}" | sort > approved-admins.txt
{
  echo '"Group","Member"'
  { for n in "$renamed" "${names[1]}" "${names[2]}" "$intruder"; do echo "\"Administrators\",\"$n\""; done
    for n in "${names[@]}"; do echo "\"Users\",\"$n\""; done
    for n in "${names[3]}" "${names[4]}"; do echo "\"Remote Desktop Users\",\"$n\""; done
  } | shuf
} > groups.csv
lab-answer intruder "$intruder"

svc() { printf '"%s","%s","%s","%s","%s"\n' "$@"; }
odd=$(shuf -n1 -e WinUpdateHelper PrintAssist NetSyncSvc TimeKeeper)
{
  echo '"Name","DisplayName","State","StartName","PathName"'
  { system=1
    for s in "Spooler|Print Spooler|spoolsv.exe" "EventLog|Windows Event Log|svchost.exe -k LocalServiceNetworkRestricted" "Schedule|Task Scheduler|svchost.exe -k netsvcs" "Winmgmt|Windows Management Instrumentation|svchost.exe -k netsvcs" "LanmanServer|Server|svchost.exe -k netsvcs" "W32Time|Windows Time|svchost.exe -k LocalService" "Dnscache|DNS Client|svchost.exe -k NetworkService" "TermService|Remote Desktop Services|svchost.exe -k NetworkService" "WSearch|Windows Search|SearchIndexer.exe" "wuauserv|Windows Update|svchost.exe -k netsvcs"; do
      IFS='|' read -r n d p <<< "$s"
      state=$(shuf -n1 -e Running Running Stopped)
      who=$(shuf -n1 -e LocalSystem LocalSystem 'NT AUTHORITY\LocalService' 'NT AUTHORITY\NetworkService')
      [ $state = Running ] && [ "$who" = LocalSystem ] && system=$((system + 1))
      svc "$n" "$d" "$state" "$who" 'C:\Windows\System32\'"$p"
    done
    svc "$odd" "Helps to keep your computer up to date" Running LocalSystem 'C:\Users\Public\Music\'"${odd,,}.exe"
    echo "$system" > /run/lab/system
  } | shuf
} > services.csv
lab-answer system "$(cat /run/lab/system)"
lab-answer service "$odd"

run=$(shuf -n1 -e OneDriveSync AudioTray ScreenHelper CloudAgent)
{
  echo '"Key","Name","Command"'
  { echo '"HKLM\Software\Microsoft\Windows\CurrentVersion\Run","SecurityHealth","C:\Windows\System32\SecurityHealthSystray.exe"'
    echo '"HKLM\Software\Microsoft\Windows\CurrentVersion\Run","PrinterMonitor","C:\Program Files\Lantern Print\monitor.exe"'
    echo '"HKCU\Software\Microsoft\Windows\CurrentVersion\Run","Calendar","C:\Program Files\Lantern Calendar\calendar.exe /tray"'
    printf '"%s","%s","%s"\n' 'HKCU\Software\Microsoft\Windows\CurrentVersion\Run' "$run" 'C:\Users\'"$intruder"'\AppData\Local\Temp\'"${run,,}.exe"
  } | shuf
} > autoruns.csv
lab-answer autorun "$run"
chown -R student:student /home/student
