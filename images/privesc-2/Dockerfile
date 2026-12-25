FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends libcap2-bin && rm -rf /var/lib/apt/lists/*
COPY Panel.java /opt/panel/
COPY station /usr/local/sbin/
COPY NOTES.txt /root/
COPY setup.sh services.sh healthy.sh /lab/
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station && cd /opt/panel && javac Panel.java
