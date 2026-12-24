#!/bin/bash
set -e
H=/home/student
mkdir -p /srv/station
owner=$(shuf -n1 -e marta ivan noor)
echo "Replace the wind sensor before spring." > /srv/station/plan.txt
chown "$owner:$owner" /srv/station/plan.txt; chmod 644 /srv/station/plan.txt
lab-answer owner "$owner"

{ echo "For the night shift only."; lab-flag group; } > /srv/station/night.txt
chown root:night /srv/station/night.txt; chmod 640 /srv/station/night.txt
echo "For the day shift only. You should not be able to read this." > /srv/station/day.txt
chmod 600 /srv/station/day.txt

flag=$(lab-flag execute)
cat > $H/unlock.sh <<T
#!/bin/bash
# Prints the code of the storage room. It is written backwards here.
echo "$(rev <<< "$flag")" | rev
T
chmod 644 $H/unlock.sh

echo "Door 1: 4471 / Door 2: 9035 / Generator: 2268" > $H/door-codes.txt
chmod 666 $H/door-codes.txt
chown student:student $H/*
chmod 755 $H

{ echo "Shift report. Only root can read it."; lab-flag sudo; } > /root/shift-report.txt
chmod 600 /root/shift-report.txt
echo 'student ALL=(root) NOPASSWD: /usr/bin/cat /root/shift-report.txt' > /etc/sudoers.d/student
chmod 440 /etc/sudoers.d/student

lab-flag process > /run/lab/token
