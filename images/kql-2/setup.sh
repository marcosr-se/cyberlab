#!/bin/bash
# gen.py invents three days of Lantern, and prints the answers. /run/lab/days has two more days, for the check of the rule.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py /srv/tables > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer recent "$(got recent)"
lab-answer exposed "$(got exposed)"
lab-answer outside "$(got outside)"
lab-answer clicks "$(got clicks)"
lab-answer silent "$(got silent)"
lab-answer laptop "$(got laptop)"
lab-answer address "$(got address)"
install -d -m 700 /run/lab/days
python3 /lab/gen.py /run/lab/days/bad > /dev/null; python3 /lab/gen.py /run/lab/days/calm calm > /dev/null
rm -f "$A" /lab/gen.py; chmod -R a+rX /srv/tables
cat > $H/detection.kql <<'Q'
// An Office program should not start a shell. Finish this rule.
DeviceProcessEvents
| where InitiatingProcessFileName == "winword.exe"
| project DeviceName, FileName
Q
cat > $H/NOTES.txt <<'N'
Three days of Lantern, until 10 March 2027 at 12:00. For this lab, that moment is now.

- On the 10th, a false invoice came by email. Its subject is: Invoice 4471 is overdue
- Office programs are winword.exe, excel.exe, powerpnt.exe and outlook.exe.
- Shells are powershell.exe, cmd.exe and wscript.exe. In IT they use them every day.
                                                                              Nina
N
chown -R student:student $H
