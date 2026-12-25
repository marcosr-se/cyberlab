FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends nftables && rm -rf /var/lib/apt/lists/* && useradd -m -s /bin/bash ada
COPY Office.java setup.sh services.sh healthy.sh /lab/
COPY nftables.conf /etc/nftables.conf
RUN chmod 700 /lab/*.sh && chmod 644 /etc/nftables.conf && javac -d /lab /lab/Office.java
