set -e
sed -i 's/allow-transfer { any; };/allow-transfer { 10.13.37.20; };/' /etc/bind/named.conf
station restart names
sed -i 's/^rocommunity public/rouser watch authpriv/' /etc/snmp/snmpd.conf
station restart state
echo "a-new-one-$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')" > /etc/lantern/stock.key
sed -i 's/--password .*/--password-file \/etc\/lantern\/stock.key/' /etc/station/services/copies
station restart copies
sed -i 's/^mynetworks = .*/mynetworks = 127.0.0.0\/8 10.13.37.25/; s/^disable_vrfy_command = .*/disable_vrfy_command = yes/' /etc/postfix/main.cf
station restart mail
