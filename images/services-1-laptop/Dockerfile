FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends smbclient redis-tools nmap && rm -rf /var/lib/apt/lists/*
COPY send-photos /usr/local/bin/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/bin/send-photos
