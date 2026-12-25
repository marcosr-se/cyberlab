FROM cyberlab/base
RUN apt-get update && apt-get install -y --no-install-recommends tcpdump && rm -rf /var/lib/apt/lists/*
COPY Old.java /opt/old/
RUN javac -d /opt/old /opt/old/Old.java
COPY setup.sh services.sh healthy.sh /lab/
COPY station /usr/local/sbin/station
RUN chmod 700 /lab/*.sh && chmod 755 /usr/local/sbin/station
