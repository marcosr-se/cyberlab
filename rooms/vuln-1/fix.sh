set -e
# "N" is what the lesson answers when dpkg asks about the settings
dpkg --force-confold -i /srv/updates/lantern-beacon_2.2_all.deb
station restart beacon
sed -i 's/^test=.*/test=off/' /etc/lantern/horn.conf
station restart horn
id=$(grep -l lantern-horn /home/student/scan/advisories/* | grep -o 'LAB-2026-[0-9]*')
echo "$id | horn: test=off, no repaired version yet | look at it again on $(python3 -c 'import datetime as d; print(d.date.today() + d.timedelta(30))')" > /root/mitigations.txt
