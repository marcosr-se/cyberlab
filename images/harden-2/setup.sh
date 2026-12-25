#!/bin/bash
# gen.py invents the case and prints its answers. Here the machine is prepared.
set -e
A=$(mktemp); mkdir -p /srv/people /srv/orders /srv/labels/out /etc/apparmor.d /etc/audit/rules.d /var/log/audit
u() { useradd -m -s /bin/bash -u "$2" "$1"; }
u vera 1001; u nina 1002; u leo 1003; u tom 1004; u mia 1005; u ada 1006
useradd -r -u 990 -U -s /usr/sbin/nologin payroll; useradd -r -u 991 -U -s /usr/sbin/nologin build
python3 /lab/gen.py /var/log/audit/audit.log /root/machines /etc/apparmor.d/labels > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer who "$(got who)"
lab-answer through "$(got through)"
lab-answer denied "$(got denied)"
lab-answer old "$(got old)"
{ got folder; got victim; got group; got library; } > /run/lab/case
chmod 600 /var/log/audit/audit.log; cp /var/log/audit/audit.log /root/audit.log

printf 'name,euros\nVera,%s\nLeo,%s\n' "$(shuf -i 2900-3900 -n1)" "$(shuf -i 2100-2800 -n1)" > /srv/people/salaries.csv
printf 'name,days\nVera,12\nLeo,9\n' > /srv/people/holidays.csv
chown vera:payroll /srv/people/salaries.csv; chmod 640 /srv/people/salaries.csv
echo 'order,lamps' > /srv/orders/june.csv
mkdir -p "$(got folder)"; echo '<svg/>' > "$(got folder)/glass.svg"

# The rule of Tom, that fills the disk
cat > /etc/audit/rules.d/lantern.rules <<'R'
# Tom: so we do not miss anything
-a always,exit -F arch=b64 -S openat -k everything
R
chmod 640 /etc/audit/rules.d/lantern.rules

# PAM without the filter for bad passwords
cat > /etc/pam.d/common-password <<'P'
# Tom: I have turned off the first line. Its messages were very annoying.
#password  requisite                    pam_pwquality.so retry=3
password   [success=1 default=ignore]   pam_unix.so obscure yescrypt
password   requisite                    pam_deny.so
password   required                     pam_permit.so
P
printf '# How a new password has to be. A line without # is in force.\nminlen = 6\n' > /etc/security/pwquality.conf

for d in scales cutter printer; do
  mkdir -p /opt/$d/lib; echo "a library of the $d" > /opt/$d/lib/lib$d.so.1
  echo "/opt/$d/lib" > /etc/ld.so.conf.d/$d.conf
done
L=$(got library)
if [ "$(got how)" = open ]; then chmod 777 "$L"; else chown tom "$L"; fi

for g in docker lxd workshop; do groupadd -f -r $g; done
usermod -a -G docker build; usermod -a -G adm ada
for p in nina leo tom mia; do usermod -a -G workshop $p; done
usermod -a -G "$(got group)" "$(got victim)"
rm -f /lab/gen.py "$A"
