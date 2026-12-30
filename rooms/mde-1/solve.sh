one() { kql --json "$1" | python3 -c 'import json,sys; r=json.load(sys.stdin)["rows"]; print(list(r[0].values())[0] if len(r)==1 else r)'; }
echo "feature=EDR in block mode"
echo "dropped=$(one 'DeviceFileEvents | where DeviceName == "lt-leo" and InitiatingProcessFileName == "MeetingTool-setup.exe" | distinct FileName')"
echo "task=$(grep -h Hidden ~/package/Scheduled*/ScheduledTasks.csv | cut -d'"' -f2)"
echo "reach=$(one 'let bad = DeviceFileEvents | where DeviceName == "lt-leo" and InitiatingProcessFileName == "MeetingTool-setup.exe" | distinct SHA256; DeviceFileEvents | where SHA256 in (bad) and DeviceName != "lt-leo" | summarize dcount(DeviceName)')"
echo "contain=Contain device"
