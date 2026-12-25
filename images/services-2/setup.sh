#!/bin/bash
# Four services that answer in a low voice, and say more than they should.
set -e
S=/etc/station/services; mkdir -p $S /etc/lantern /var/log/lantern /srv/brochures /srv/backups /srv/homes /srv/scans
install -d -o bind -g bind /run/named
all=(ada leo nina tom mia); for p in "${all[@]}"; do useradd -m -s /bin/bash $p; done
word() { echo "$(shuf -n1 -e harbour cinder anchor meadow copper lantern willow)-$(shuf -i 1000-9999 -n1)"; }

# 1. A machine that is in no page, and is in the list
name=$(shuf -n1 -e old-payroll camera-door test-shop first-website); ip=$(shuf -i 60-90 -n1)
printf '%-12s IN A    10.13.37.%s\n%-12s IN TXT  "Not in use since 2024. Do not switch it off without asking Leo"\n' "$name" "$ip" "$name" >> /var/lib/bind/lantern.lab.zone
lab-answer names "$name"

# 2. A password in the command line, for whoever can see the list of programs
pass=$(word); echo "$pass" > /etc/lantern/stock.key; chmod 600 /etc/lantern/stock.key; echo "$pass" > /run/lab/pass; lab-answer state "$pass"
pw=$(od -An -N9 -tx1 /dev/urandom | tr -d ' \n')
printf '# The program that watches uses this name and this password (SHA and AES)\nname=watch\npassword=%s\n' "$pw" > /etc/lantern/watch.key; chmod 600 /etc/lantern/watch.key
mkdir -p /var/lib/snmp; echo "createUser watch SHA \"$pw\" AES \"$pw\"" > /var/lib/snmp/snmpd.conf; chown -R Debian-snmp:Debian-snmp /var/lib/snmp

# 3. Three names, and only one is of somebody who works here
here=$(shuf -n1 -e "${all[@]}"); others=$(shuf -n2 -e omar sara iker pablo elsa)
{ echo "$here"; echo "$others"; } | shuf > /srv/brochures/three-names.txt; cp /srv/brochures/three-names.txt /run/lab/three; lab-answer mail "$here"

service() { printf '#!/bin/bash\nexec %s\n' "$2" > $S/$1; chmod 755 $S/$1; }
service names "named -f -u bind -c /etc/bind/named.conf"
service state "snmpd -f -I -smux -Lo -u Debian-snmp -g Debian-snmp"
postfix check
# The program itself, and not the one that starts it: "station" has to be able to stop it
service mail "/usr/lib/postfix/sbin/master -s"
service copies "stock-copy --password $pass"

# The record of the names, during a week. The second server copies the list every night, and somebody else did it once
awk -v seed="$((RANDOM * 32768 + RANDOM))" -v odd="$name" '
  function r(n) { return int(rand() * n) }
  function ask(d, t, ip, what, kind) { printf "%02d-Jun-2027 %02d:%02d:%02d queries: client 10.13.37.%d#%d: query: %s IN %s\n", d, int(t / 3600), int(t / 60) % 60, t % 60, ip, 20000 + r(40000), what, kind }
  BEGIN {
    srand(seed); n = split("www files printer mail watch", all, " ")
    for (d = 14; d <= 20; d++) {
      ask(d, 7200 + r(60), 20, "lantern.lab", "AXFR")
      for (i = 0; i < 170; i++) ask(d, 28800 + r(36000), 31 + r(18), all[1 + r(n)] ".lantern.lab", r(9) ? "A" : "MX")
    }
    d = 15 + r(5); t = 33000 + r(20000); bad = 51 + r(8); ask(d, t, bad, "lantern.lab", "NS"); ask(d, t + 9, bad, "lantern.lab", "AXFR"); ask(d, t + 40, bad, odd ".lantern.lab", "A")
    print "10.13.37." bad > "/run/lab/bad"
  }' | sort > /var/log/named/queries.log
lab-answer alarm "$(cat /run/lab/bad)"
