#!/bin/bash
# A server that nobody has looked after. What changes each time: names, ports, addresses, and the way in which somebody climbed.
set -e
S=/etc/station/services; L=/var/log/foundry
mkdir -p $S $L /opt/foundry/old /var/lib/foundry /var/backups/foundry /srv/orders /srv/drawings /srv/tools
groupadd office; for p in ada leo nina tom mia; do useradd -m -s /bin/bash -G office $p; done
find / -xdev -perm -4000 -type f 2>/dev/null | sort > /root/clean.txt
service() { printf '#!/bin/bash\n%s\n' "$2" > $S/$1; chmod 755 $S/$1; }
service website "exec lab-site"; service ssh "exec /usr/sbin/sshd -D"; echo $(shuf -i 20-90 -n1) > /var/lib/foundry/today
service memory "(sleep 1; echo SET orders \$(cat /var/lib/foundry/today) | nc -N -w 2 127.0.0.1 6379) &
exec setpriv --reuid redis --regid redis --init-groups redis-server /etc/redis/memory.conf"
for m in july august september; do echo "Orders of $m. Names, addresses and telephones." > /srv/orders/$m.csv; done; chmod 750 /srv/orders
for d in vase lamp bowl; do echo "The drawing of the $d" > /srv/drawings/$d.txt; done; chown -R root:office /srv/drawings; chmod 750 /srv/drawings

# The doors: a forgotten service, the memory, and SSH
old=$(shuf -n1 -e raffle survey guestbook quiz); port=$(shuf -n1 -e 3000 7000 8081 8888 9000)
service $old "trap 'kill \$!; exit' TERM
while true; do echo 'The summer party of 2019' | nc -l -N $port & wait \$!; done"; echo "$port" > /run/lab/old
sed -i 's/^bind .*/bind 0.0.0.0/; s/^protected-mode .*/protected-mode no/' /etc/redis/memory.conf; grep -q '^bind 0' /etc/redis/memory.conf
printf 'PermitRootLogin yes\nPasswordAuthentication yes\nKbdInteractiveAuthentication no\n' > /etc/ssh/sshd_config.d/foundry.conf; ssh-keygen -A >/dev/null
word=glass$(shuf -i 1960-1999 -n1); echo "tom:$word" | chpasswd; echo "$word" > /run/lab/tom
ssh-keygen -q -t ed25519 -N '' -C ada@home -f /run/lab/ada; install -d -m 700 -o ada -g ada /home/ada/.ssh; install -m 600 -o ada -g ada /run/lab/ada.pub /home/ada/.ssh/authorized_keys

# The six ways up
rule() { echo "$2" > /etc/sudoers.d/$1; chmod 440 /etc/sudoers.d/$1; }
rule ada "ada ALL=(root) NOPASSWD: /usr/local/sbin/station restart website"; rule nina "nina ALL=(root) NOPASSWD: /usr/bin/less /var/log/foundry/oven.log"
cp /usr/bin/find /usr/local/bin/seek; chmod 4755 /usr/local/bin/seek
cp /usr/bin/tar /usr/local/bin/pack; setcap cap_dac_override=ep /usr/local/bin/pack
printf '#!/bin/bash\n# Every night at 3:30, as root\ncat /srv/orders/*.csv | wc -l > /var/lib/foundry/orders.txt\n/usr/local/bin/pack -czf /var/backups/foundry/orders.tgz -C /srv orders\n' > /opt/foundry/night.sh
chown root:office /opt/foundry/night.sh; chmod 775 /opt/foundry/night.sh; echo "30 3 * * * root /opt/foundry/night.sh" > /etc/cron.d/night
printf '# The small programs of the foundry\nexport PATH=/srv/tools:$PATH\n' > /etc/profile.d/tools.sh; printf '#!/bin/bash\necho "The oven is at 1120 degrees."\n' > /srv/tools/oven; chmod 755 /srv/tools/oven; chown -R root:office /srv/tools; chmod 775 /srv/tools
root=$(shuf -n1 -e furnace ember crystal amber)-$(shuf -i 1000-9999 -n1); echo "root:$root" | chpasswd; echo "$root" > /run/lab/word
f=/opt/foundry/old/$(shuf -n1 -e install first-day move).sh; printf '#!/bin/bash\n# The day when we put this machine here\necho "root:%s" | chpasswd\n' "$root" > $f; chmod 755 $f; echo $f > /run/lab/file
for h in $(seq 0 23); do printf '2027-09-20 %02d:00 the oven is at %s degrees\n' $h "$(shuf -i 1090-1130 -n1)"; done > $L/oven.log; chmod 640 $L/oven.log

# Last night
python3 /lab/night.py $L > /run/lab/night; rm /lab/night.py
got() { sed -n "s/^$1=//p" /run/lab/night; }
lab-answer came "$(got came)"; lab-answer way "$(got way)"; lab-answer call "$(got call)"; lab-answer back "$(got back)"
back=$(got back); echo $back > /run/lab/back
case $back in
  */authorized_keys) ssh-keygen -q -t ed25519 -N '' -C "backup@foundry" -f /run/lab/other; cat /run/lab/other.pub >> $back; rm /run/lab/other ;;
  *) printf '# This file belongs to the lab, and does nothing. In a real case, here there is a line that opens the door every night.\n17 4 * * * root /usr/bin/true\n' > $back ;;
esac
chmod 640 $L/*.log
