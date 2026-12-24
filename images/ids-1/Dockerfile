FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash student
# Suricata is not in this version of Debian, only among its newer packages.
RUN echo 'deb http://deb.debian.org/debian bookworm-backports main' > /etc/apt/sources.list.d/backports.list \
 && apt-get update && apt-get install -y --no-install-recommends nftables && apt-get install -y --no-install-recommends -t bookworm-backports suricata \
 && rm -rf /var/lib/apt/lists/* && suricata --build-info | grep -q '^This is Suricata'
COPY App.java /srv/site/App.java
COPY nftables.conf /etc/nftables.conf
COPY ids-try /usr/local/bin/
COPY setup.sh services.sh healthy.sh gen.py netpcap.py /lab/
RUN chmod 755 /usr/local/bin/ids-try && chmod 700 /lab/*
