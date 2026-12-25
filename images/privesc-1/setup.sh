#!/bin/bash
# The head office: five people, and the favours that root has been giving for years.
set -e
mkdir -p /etc/lantern /opt/lantern /var/lib/lantern /var/log/lantern /var/backups/lantern /srv/orders /srv/shared
groupadd office; groupadd signs
for p in ada leo nina tom mia; do useradd -m -s /bin/bash -G office $p; done
usermod -aG signs leo; usermod -aG signs nina
# What was here on the day when the server was new
find / -xdev -perm -4000 -type f 2>/dev/null | sort > /root/clean.txt

echo "Welcome to Lantern. The shop opens at nine." > /etc/lantern/banner.txt
for m in march april may; do echo "Orders of $m. Names, addresses and telephones." > /srv/orders/$m.csv; done
chmod 750 /srv/orders
printf '#!/bin/bash\n# Makes the copy of the orders. It needs no words\ntar -czf "/var/backups/lantern/orders-$(date +%%F).tgz" -C /srv orders && echo "The copy is made."\n' > /usr/local/sbin/save-orders
printf '#!/bin/bash\n[ "$*" = "restart website" ] && echo "website: restarted" || echo "Usage: station restart website"\n' > /usr/local/sbin/station
chmod 755 /usr/local/sbin/save-orders /usr/local/sbin/station

# 1. sudo
rule() { echo "$2" > /etc/sudoers.d/$1; chmod 440 /etc/sudoers.d/$1; }
rule ada "ada ALL=(root) NOPASSWD: /usr/local/sbin/station restart website"
rule leo "leo ALL=(root) NOPASSWD: /usr/bin/nano /etc/lantern/banner.txt"
rule nina "nina ALL=(root) NOPASSWD: /usr/bin/nano /etc/lantern/banner.txt"
rule tom "tom ALL=(root) NOPASSWD: /usr/bin/tar *"

# 2. SUID: the one for the intern, and one that somebody left yesterday. This last one is a copy of "true": it does nothing.
cp /usr/bin/tail /usr/local/bin/show-log; chmod 4755 /usr/local/bin/show-log
odd=$(shuf -n1 -e /usr/lib/locale/loc-sync /usr/share/fonts-sync /var/lib/misc/db-check /usr/lib/man-cache /var/cache/ldconfig/ld-check)
mkdir -p "${odd%/*}"; cp /usr/bin/true "$odd"; chmod 4755 "$odd"
lab-answer odd "$odd"; echo "$odd" > /run/lab/odd
echo "The safe is behind the clock. $(lab-flag prove)" > /root/safe.txt; chmod 600 /root/safe.txt
for i in $(seq 40); do echo "2027-06-14T0$((i / 5 + 1)):$((i % 50 + 10)):07Z order $((7000 + i)): the printer does not answer. Customer: $(shuf -n1 -e Ada Omar Sara Iker Leo) $(shuf -n1 -e Reyes Costa Moreau Berg), 9$(shuf -i 10000000-99999999 -n1)"; done > /var/log/lantern/error.log
chown root:adm /var/log/lantern/error.log; chmod 640 /var/log/lantern/error.log

# 3. The night of root
jobs=$(shuf -n1 -e jobs night small-jobs extra); dir=/srv/shared/$jobs; mkdir $dir
echo "30 3 * * * root /opt/lantern/nightly.sh" > /etc/cron.d/nightly; chmod 644 /etc/cron.d/nightly
printf '#!/bin/bash\n# Every night at 3:30, as root\n/opt/lantern/clean.sh\n# The small jobs of the office\nfor job in %s/*.sh; do bash "$job"; done\n' $dir > /opt/lantern/nightly.sh
printf '#!/bin/bash\n# The labels of yesterday\nrm -f /tmp/labels/*\n' > /opt/lantern/clean.sh
printf '# How many orders there are, for the screen of the entrance\ncat /srv/orders/*.csv | wc -l > /var/lib/lantern/orders.txt\n' > $dir/count-orders.sh
printf '# The old copies\nfind /var/backups/lantern -name "*.tgz" -mtime +90 -delete\n' > $dir/old-copies.sh
chmod 755 /opt/lantern/*.sh; chown tom:office $dir/count-orders.sh; chown root:office $dir/old-copies.sh $dir; chmod 775 $dir; chmod 644 $dir/*.sh
lab-answer task "$dir"; echo "$dir" > /run/lab/jobs

# Yesterday: who asked root for something, and which programs started
who=$(shuf -n1 -e leo nina tom)
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v who="$who" -v odd="$odd" '
  function r(n) { return int(rand() * n) }
  function clock(t) { return sprintf("2027-06-14T%02d:%02d:%02dZ", int(t / 3600), int(t / 60) % 60, t % 60) }
  function log_in(t, user) { print clock(t), "sshd: Accepted publickey for", user, "from 10.0.4." (10 + index("ada leo nina tom mia", user)) > "/var/log/auth.log" }
  function start(t, user, parent, command) { print clock(t), user, parent, "->", command > "/var/log/lantern/programs.log" }
  function favour(t, user, command) { print clock(t), "sudo: " user " : PWD=/home/" user " ; USER=root ; COMMAND=" command > "/var/log/auth.log"; start(t, user, "bash", "sudo " command); start(t, "root", "sudo", command) }
  BEGIN {
    srand(seed); nano = "/usr/bin/nano /etc/lantern/banner.txt"; tar = "/usr/bin/tar -czf /var/backups/lantern/orders.tgz /srv/orders"
    split("ada leo nina tom mia", all, " "); for (i = 1; i <= 5; i++) log_in(28000 + r(3000), all[i])
    # one visit every forty minutes, more or less: the two of the screen take turns
    n = 12; at = 1 + 3 + r(7)
    for (i = 1; i <= n; i++) {
      t = 30600 + i * 2400 + r(900); user = (r(2) ? "leo" : "nina")
      if (i == at) { user = who; if (who != "tom") favour(t - 1500 - r(300), who == "leo" ? "nina" : "leo", nano) }
      else if (i % 5 == 0) user = "tom"
      favour(t, user, user == "tom" ? tar : nano)
      if (user == "tom") start(t + 1, "root", "tar", "gzip")
      if (i == at) {
        p = who == "tom" ? "tar" : "nano"; start(t += 20 + r(60), "root", p, "sh"); start(t += 9 + r(20), "root", "sh", "id"); start(t += 20 + r(30), "root", "sh", "ls /root")
        start(t += 30 + r(60), "root", "sh", "cp /usr/bin/true " odd); start(t += 10 + r(20), "root", "sh", "chmod u+s " odd)
      }
    }
    for (i = 0; i < 4; i++) favour(31000 + i * 9000 + r(4000), "ada", "/usr/local/sbin/station restart website")
    for (i = 0; i < 3; i++) { start(30000 + i * 700 + r(600), "mia", "bash", "show-log /var/log/lantern/error.log") }
    start(12600, "root", "cron", "sh"); start(12600, "root", "sh", "/opt/lantern/nightly.sh")
    for (i = 0; i < 24; i++) start(i * 3600 + 60, "www", "java", "./label " substr("ABCDEFGH", 1 + r(8), 1) r(900))
  }'
for f in /var/log/auth.log /var/log/lantern/programs.log; do sort -s -k1,1 -o $f $f; chmod 640 $f; done
lab-answer climbed "$who"
