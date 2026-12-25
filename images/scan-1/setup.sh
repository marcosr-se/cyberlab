#!/bin/bash
# gen.py invents the case and prints its answers. Here the packages are installed and the services prepared.
set -e
S=/etc/station/services; H=/root; A=$(mktemp); mkdir -p $S /etc/lantern /var/log/lantern /srv/updates
python3 /lab/gen.py $H/scan /lab/debs > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer window "$(got window)"
lab-answer seen "$(got seen)"
lab-answer hidden "$(got hidden)"
lab-answer late "$(got late)"
lab-answer visitor "$(got visitor)"
got case > /run/lab/case
cp /lab/guide.txt $H/scan/
for p in /lab/debs/now/* /lab/debs/new/*; do
  find "$p" -type d -exec chmod 755 {} +; chmod 644 "$p"/DEBIAN/control "$p"/usr/share/doc/*/*
  dpkg-deb --root-owner-group -b "$p" "${p%/*}/" >/dev/null
done
dpkg -i /lab/debs/now/*.deb >/dev/null
cp /lab/debs/new/*.deb /srv/updates/
rm -rf /lab/debs /lab/gen.py /lab/web.py /lab/guide.txt "$A"

printf 'lamps=%s\nstock_password=k-%s\n' "$(shuf -i 120-890 -n1)" "$(shuf -i 100000-999999 -n1)" > /etc/lantern/web.conf
chgrp www /etc/lantern/web.conf; chmod 640 /etc/lantern/web.conf
install -o www -g www -m 644 /dev/null /var/log/lantern/website.log
ssh-keygen -A >/dev/null
useradd -m -s /bin/bash ada
# The account of the scanner: its key works only from the address of the scanner
useradd -m -s /bin/bash scan; ssh-keygen -q -t ed25519 -N '' -C scanner -f /run/lab/scan
install -d -m 700 -o scan -g scan /home/scan/.ssh
{ printf 'from="10.13.37.40" '; cat /run/lab/scan.pub; } > /home/scan/.ssh/authorized_keys
chown scan:scan /home/scan/.ssh/authorized_keys; chmod 600 /home/scan/.ssh/authorized_keys; rm /run/lab/scan /run/lab/scan.pub

service() { printf '#!/bin/bash\nexec %s\n' "$2" > $S/$1; chmod 755 $S/$1; }
service website "setpriv --reuid www --regid www --init-groups python3 /usr/lib/lantern/web.py"
service ssh "/usr/sbin/sshd -D -E /var/log/auth.log"
