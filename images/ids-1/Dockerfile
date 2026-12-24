FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
RUN apt-get update && apt-get install -y --no-install-recommends nftables suricata && rm -rf /var/lib/apt/lists/*
COPY App.java /srv/site/App.java
COPY nftables.conf /etc/nftables.conf
COPY ids-try /usr/local/bin/
COPY setup.sh services.sh healthy.sh gen.py netpcap.py /lab/
RUN chmod 755 /usr/local/bin/ids-try && chmod 700 /lab/*
