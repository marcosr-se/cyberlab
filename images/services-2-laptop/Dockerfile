FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends bind9-dnsutils snmp nmap && rm -rf /var/lib/apt/lists/*
COPY setup.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
