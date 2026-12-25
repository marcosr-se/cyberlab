set -e
f=/etc/ssh/sshd_config
sed -i 's/^MaxAuthTries .*/MaxAuthTries 4/; s/^X11Forwarding .*/X11Forwarding no/' $f
chmod 600 $f; sshd -t; station restart ssh
IFS=';' read -r finding _ version _ _ tool _ < /run/lab/case
dpkg -i /srv/updates/lantern-web_*.deb "/srv/updates/${tool}_"*.deb
station restart website
echo "$finding | false positive | $version already has the repair, the changelog says it | Ada | 2027-12-31" >> /root/scan/exceptions.txt
echo "AllowTcpForwarding | exception | the copies of the night travel inside SSH | Nina | 2027-08-31" >> /root/scan/exceptions.txt
