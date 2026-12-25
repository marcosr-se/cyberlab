FROM cyberlab/base
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends bind9 bind9-dnsutils snmpd snmp postfix && rm -rf /var/lib/apt/lists/*
COPY named.conf /etc/bind/
COPY lantern.lab.zone /var/lib/bind/
COPY snmpd.conf /etc/snmp/
COPY main.cf /etc/postfix/
COPY exports /etc/
COPY stock-copy /usr/local/bin/
COPY station /usr/local/sbin/
COPY NOTES.txt /root/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station /usr/local/bin/stock-copy && mkdir -p /var/log/named && chown bind:bind /var/log/named
