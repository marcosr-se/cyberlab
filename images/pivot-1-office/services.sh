#!/bin/bash
# The papers of this machine come from the website, before anything else starts.
until [ -s /lab/plan/code ]; do nc -l -p 1 | tar -C /lab/plan -x 2>/dev/null; sleep 0.2; done
install -d -m 700 -o ada -g ada /home/ada/.ssh; install -m 600 -o ada -g ada /lab/plan/ada.pub /home/ada/.ssh/authorized_keys
install -m 644 -o ada -g ada /lab/plan/report.csv /home/ada/report.csv
nft -f /etc/nftables.conf; /usr/sbin/sshd
code=$(cat /lab/plan/code) extra=$(cat /lab/plan/extra); rm -r /lab/plan
exec setpriv --reuid www --regid www --init-groups java -Xmx32m -XX:TieredStopAtLevel=1 -Djava.net.preferIPv4Stack=true -cp /lab Office "$code" "$extra"
