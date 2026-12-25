#!/bin/bash
# The machine of the office: three old services, and each one says more than it should.
set -e
S=/etc/station/services; mkdir -p $S /srv/office /srv/catalogue /srv/photos /var/log/lantern /run/lab/plan
groupadd office
for p in ada leo nina tom mia; do useradd -m -s /bin/bash -G office $p; done
word() { echo "$(shuf -n1 -e harbour cinder anchor meadow copper lantern willow)-$(shuf -i 1000-9999 -n1)"; }

# 1. The shared folders. "office" is open to guests, and it has a paper that is not for guests
ending=$(shuf -n1 -e 2025 2026 2027)
echo "Table lamp, 45. Reading lamp, 60. Lamp of the sea, 120." > /srv/catalogue/prices.txt
echo "Monday: Porto. Tuesday: Lisbon. Wednesday: nothing yet." > /srv/office/deliveries.txt
echo "The key of the archive is behind the clock." > /srv/office/new-people.txt
printf 'WHAT EACH PERSON EARNS\nada 2900, leo 2300, nina 2250, tom 2100, mia 950\n%s\n' "$(lab-flag share)" > /srv/office/salaries-$ending.txt
chown -R root:office /srv/office; chmod 2777 /srv/office; chmod 666 /srv/office/*
nina=$(word); printf '%s\n%s\n' "$nina" "$nina" | smbpasswd -s -a nina >/dev/null
printf 'username = nina\npassword = %s\n' "$nina" > /run/lab/plan/nina.txt; echo "$nina" > /run/lab/nina

# 2. FTP: the password of Tom goes through the wire every few seconds
tom=$(word); echo "tom:$tom" | chpasswd; lab-answer plain "$tom"; echo "$tom" > /run/lab/plan/tom.txt; getent shadow tom | cut -d: -f2 > /run/lab/tom-before
chown tom:office /srv/photos
ssh-keygen -A > /dev/null; ssh-keygen -q -t ed25519 -N '' -C tom@laptop -f /run/lab/plan/id_ed25519
mv /run/lab/plan/id_ed25519.pub /root/tom.pub
install -d -m 700 -o tom -g tom /home/tom/.ssh; install -m 600 -o tom -g tom /dev/null /home/tom/.ssh/authorized_keys
echo root >> /etc/ftpusers; mkdir -p /var/run/vsftpd/empty

# 3. The memory of the website
{ for p in ada leo nina; do c=$(od -An -N12 -tx1 /dev/urandom | tr -d ' \n'); echo "SET session:$c $p"; [ $p = ada ] && echo "$c" > /run/lab/ada; done
  echo "SET note:ada \"$(lab-flag session)\""; echo 'SET note:leo "Buy a cake for Mia"'; echo "SET visits $(shuf -i 100-400 -n1)"; } > /run/lab/memory

service() { printf '#!/bin/bash\nexec %s\n' "$2" > $S/$1; chmod 755 $S/$1; }
service shares "smbd --foreground --no-process-group"
service ftp "vsftpd /etc/vsftpd.conf"
service redis "runuser -u redis -- redis-server /etc/redis/lantern.conf"
service ssh "/usr/sbin/sshd -D"
service website "lab-site"

# The record of the shared folder, on a day of last week. One computer changed the name of everything in two minutes
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v tag="$(shuf -n1 -e locked crypt sealed)" '
  function r(n) { return int(rand() * n) }
  function say(t, user, ip, what, path) { printf "%02d:%02d:%02d|%s|10.13.37.%d|%s|ok|%s\n", int(t / 3600), int(t / 60) % 60, t % 60, user, ip, what, path }
  BEGIN {
    srand(seed); n = split("ada leo nina tom mia", who, " "); first = 31 + r(20)
    for (i = 1; i <= n; i++) ip[i] = first + i * 3 + r(3)
    split("orders bills letters plans", dir, " ")
    for (i = 0; i < 900; i++) { k = 1 + r(n); f = dir[1 + r(4)] "/" (100 + r(260)) ".odt"; say(29000 + r(33000), who[k], ip[k], r(4) ? "openat" : "pwrite", f) }
    t = 32000 + r(4000); for (i = 0; i < 330; i++) say(t += 20 + r(50), "tom", ip[4], "renameat", "photos/IMG_" (4000 + i) ".jpg|photos/shop-" (1000 + i) ".jpg")
    do bad = 1 + r(n); while (bad == 4)
    t = 45000 + r(9000)
    for (d = 1; d <= 4; d++) for (i = 0; i < 65; i++) { f = dir[d] "/" (100 + i) ".odt"; if (i % 3 == 0) t++; say(t, who[bad], ip[bad], "openat", f); say(t, who[bad], ip[bad], "renameat", f "|" f "." tag) }
    print "10.13.37." ip[bad] > "/run/lab/bad"
  }' | sort > /var/log/lantern/shares.log
lab-answer alarm "$(cat /run/lab/bad)"
