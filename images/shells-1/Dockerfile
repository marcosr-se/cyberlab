FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends nftables && rm -rf /var/lib/apt/lists/*
COPY App.java /srv/site/App.java
COPY nftables.conf /etc/nftables.conf
COPY README.txt /root/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh
