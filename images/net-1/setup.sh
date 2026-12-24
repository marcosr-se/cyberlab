#!/bin/bash
set -e
S=/etc/station/services
mkdir -p $S
lab-flag talk > /etc/station/talk.flag
lab-flag hidden > /etc/station/hidden.flag
chmod 600 /etc/station/*.flag
service() { printf '#!/bin/bash\nexec java -Xmx32m -cp /opt/station Station %s\n' "$2" > "$S/$1"; chmod 755 "$S/$1"; }
service weather "weather 5000"
service website "web 80"
# between one and four more ports, all of them in nmap's list of common ports
n=$(shuf -i 1-4 -n1)
service sensors "sensors $(shuf -n "$n" -e 3000 7000 8080 8888 9000 | tr '\n' ' ')"
lab-answer ports $((n + 3))
# far from the common ports
port=$(shuf -i 41000-41499 -n1)
service debug "debug $port"
lab-answer hidden-port "$port"
printf '#!/bin/bash\nexec /usr/sbin/sshd -D\n' > $S/ssh; chmod 755 $S/ssh
ssh-keygen -A >/dev/null
