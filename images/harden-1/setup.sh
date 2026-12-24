#!/bin/bash
# A server that has grown for years. The names, and what changes at night, are different every time.
set -e
S=/etc/station/services; mkdir -p $S /etc/lantern /var/lib/lantern /var/log/lantern /var/backups/lantern
service() { printf '#!/bin/bash\nexec %s\n' "$2" > $S/$1; chmod 755 $S/$1; }
as_www="setpriv --reuid www --regid www --init-groups python3 /opt/lantern/lantern.py"
service website "$as_www website"
service stock "$as_www stock"
service ssh "/usr/sbin/sshd -D -E /var/log/auth.log"
service tasks "cron -f"

# 1. A service that nobody remembers
old=$(shuf -n1 -e survey raffle guestbook quiz); port=$(shuf -n1 -e 3000 7000 8080 8888 9000)
service $old "$as_www old $old $port"
lab-answer extra "$port"; echo "$old $port" > /run/lab/old

# 2. The stock listens everywhere, and 7. its key can be read by everybody
printf '# Settings of the stock\n# listen: the address where it waits. 0.0.0.0 is all of them\nlisten=0.0.0.0\nport=5432\n' > /etc/lantern/stock.conf
od -An -N16 -tx1 /dev/urandom | tr -d ' \n' > /etc/lantern/stock.key; echo >> /etc/lantern/stock.key
chown www:www /etc/lantern/stock.key; chmod 644 /etc/lantern/*
echo "lamps;$(shuf -i 120-890 -n1)" > /var/lib/lantern/stock.csv

# 3. SSH with passwords, also for root
echo "root:lantern" | chpasswd; echo "ada:tide-4481" | chpasswd
ssh-keygen -A >/dev/null

# 4. Somebody who has left, with a password and a key
gone=$(shuf -n1 -e tom leo nina omar sara)
useradd -m -s /bin/bash $gone; usermod -aG sudo $gone; echo "$gone:summer2019" | chpasswd
ssh-keygen -q -t ed25519 -N '' -C $gone@old-laptop -f /run/lab/gone
install -d -m 700 -o $gone -g $gone /home/$gone/.ssh /home/$gone/drawings
install -m 600 -o $gone -g $gone /run/lab/gone.pub /home/$gone/.ssh/authorized_keys
echo "The lamp of 1987: height 40 cm, glass 6 mm." > /home/$gone/drawings/first-lamp.txt; chown $gone:$gone /home/$gone/drawings/first-lamp.txt
lab-answer leaver "$gone"; echo "$gone" > /run/lab/name

# 5. Everything, "only for today"
echo "ada ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/ada; chmod 440 /etc/sudoers.d/ada

# 6. A task of root that anybody can change
task=$(shuf -n1 -e copy-stock save-stock keep-stock)
cat > /opt/lantern/$task.sh <<T
#!/bin/bash
# Every two minutes: a copy of the stock, in case something breaks
cp /var/lib/lantern/stock.csv /var/backups/lantern/stock.csv
echo "\$(date '+%F %T') copy made" >> /var/log/lantern/$task.log
T
chmod 777 /opt/lantern/$task.sh; /opt/lantern/$task.sh
echo "*/2 * * * * root /opt/lantern/$task.sh" > /etc/cron.d/$task; chmod 644 /etc/cron.d/$task
lab-answer task "/opt/lantern/$task.sh"; echo "$task" > /run/lab/task

# 8. What to watch, and what will change tonight
printf '%s\n' /etc/ssh/sshd_config /etc/sudoers.d/ada /etc/cron.d/$task /opt/lantern/$task.sh /etc/lantern/stock.conf /etc/lantern/stock.key /etc/passwd /var/log/lantern/$task.log > /root/watch.txt
night=$(shuf -n1 -e /etc/ssh/sshd_config /etc/sudoers.d/ada /etc/cron.d/$task /etc/lantern/stock.conf)
lab-answer night "$night"; echo "$night" > /run/lab/night
