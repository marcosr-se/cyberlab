#!/bin/bash
# gen.py invents the company, its records and the case, and prints the answers. Nothing in it is real.
set -e
H=/home/student; A=$(mktemp)
python3 /lab/gen.py $H/meridian > "$A"
got() { sed -n "s/^$1=//p" "$A"; }
lab-answer silent "$(got silent)"
lab-answer clock "$(got clock)"
lab-answer since "$(got since)"
lab-answer how "$(got how)"
lab-answer second "$(got second)"
lab-answer much "$(got much)"
lab-answer time "$(got time)"
mv $H/meridian/.machine /run/lab/case; rm -f "$A" /lab/gen.py
chown -R student:student $H
read -r _ _ _ _ _ _ printers updates < /run/lab/case

# This machine is files, the file server. Its people, and the programs of the shop
S=/etc/station/services; K=/run/lab/keys; mkdir -p $S $K /opt/meridian /var/lib/meridian /srv/files; chmod 700 $K
printf '#!/bin/bash\nexec /usr/sbin/sshd -D\n' > $S/ssh; printf '#!/bin/bash\nexec cron -f\n' > $S/tasks; chmod 755 $S/*
ssh-keygen -A > /dev/null
key() { ssh-keygen -q -t ed25519 -N '' -C "$2" -f "$K/$1"; }
key hugo hugo@meridian; key pablo pablo@meridian; key ghost user@laptop; key evil hugo@home
for p in hugo elena maps photos stock; do useradd -m -s /bin/bash $p; done
for p in maps photos stock; do key $p $p@web; done
for p in hugo maps photos stock; do install -d -m 700 -o $p -g $p /home/$p/.ssh; install -m 600 -o $p -g $p $K/$p.pub /home/$p/.ssh/authorized_keys; done
echo "hugo ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/hugo
printf '# The programs of the shop. See README.txt: until December, leave it\nmaps ALL=(root) NOPASSWD: ALL\nphotos ALL=(root) NOPASSWD: ALL\nstock ALL=(root) NOPASSWD: ALL\n' > /etc/sudoers.d/shop
sed "s/@UPDATES@/$(printf '%-15s' "$updates")/; s/@PRINTERS@/$(printf '%-15s' "$printers")/" /lab/README.txt > /root/README.txt

# What is open: SSH with passwords and with root, everything for Elena, and a script of root that anybody can change
echo "elena ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/elena; chmod 440 /etc/sudoers.d/*
echo "elena:compass$(shuf -i 10-99 -n1)" | chpasswd
for f in customers orders invoices subscribers drawings; do mkdir /srv/files/$f; echo "Invented data, for a lesson." > /srv/files/$f/2027.csv; done; chmod 750 /srv/files
printf '#!/bin/bash\n# Every night at 3:00, as root: counts the files, so that tomorrow we know if one is missing\nfind /srv/files -type f | wc -l > /var/lib/meridian/count.txt\n' > /opt/meridian/nightly.sh
chmod 777 /opt/meridian/nightly.sh
echo "0 3 * * * root /opt/meridian/nightly.sh" > /etc/cron.d/nightly; chmod 644 /etc/cron.d/nightly
